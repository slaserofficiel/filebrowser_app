import 'dart:io';
import 'dart:convert';
import 'package:test/test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:filebrowser_app/data/models/file_item_model.dart';
import 'package:filebrowser_app/data/models/share_link_model.dart';
import 'package:filebrowser_app/core/constants/api_constants.dart';
import 'package:filebrowser_app/core/errors/exceptions.dart';

/// Version de test de FilebrowserApi qui utilise dart:io HttpClient
/// (pas de flutter_secure_storage → fonctionne avec `dart test`).
/// Ces tests appellent réellement http://192.168.12.84:8088.
class FilebrowserApiTestImpl {
  String? _token;
  String? _cachedServerUrl;

  Future<String> get _baseUrl async {
    if (_cachedServerUrl != null) return _cachedServerUrl!;
    final prefs = await SharedPreferences.getInstance();
    final url = prefs.getString(ApiConstants.serverUrlKey);
    if (url == null) throw ApiException(0, 'URL serveur non configurée');
    _cachedServerUrl = url;
    return url;
  }

  Future<void> login(String serverUrl, String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(ApiConstants.serverUrlKey, serverUrl);
    _cachedServerUrl = serverUrl;

    final httpClient = HttpClient();
    try {
      final request = await httpClient.postUrl(Uri.parse('$serverUrl${ApiConstants.loginEndpoint}'));
      request.headers.set('Content-Type', 'application/json');
      request.write('{"username":"$username","password":"$password"}');

      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();

      if (response.statusCode == 200) {
        _token = body.replaceAll('"', '');
      } else if (response.statusCode == 403) {
        throw AuthException('Identifiants incorrects');
      } else {
        throw NetworkException('HTTP ${response.statusCode}: $body');
      }
    } on SocketException catch (e) {
      throw NetworkException('Connexion refusée: $e');
    } finally {
      httpClient.close();
    }
  }

  Future<void> logout() async {
    _token = null;
    _cachedServerUrl = null;
  }

  Future<bool> isLoggedIn() async => _token != null;

  Future<List<FileItemModel>> listDirectory(String path) async {
    final base = await _baseUrl;
    final encodedPath = Uri.encodeFull(path);
    final response = await _rawGet('$base${ApiConstants.resourcesEndpoint}$encodedPath');

    final data = json.decode(response) as Map<String, dynamic>;
    return (data['items'] as List<dynamic>? ?? [])
        .map((e) => FileItemModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<String> getFileContent(String path) async {
    final base = await _baseUrl;
    final encodedPath = Uri.encodeFull(path);
    return _rawGet('$base${ApiConstants.rawEndpoint}$encodedPath');
  }

  Future<void> uploadFile(
    String remotePath,
    String localFilePath, {
    void Function(double progress)? onProgress,
  }) async {
    final base = await _baseUrl;
    final encodedPath = Uri.encodeFull(remotePath);

    final file = File(localFilePath);
    final bytes = await file.readAsBytes();
    final fileName = localFilePath.split('/').last;

    final httpClient = HttpClient();
    try {
      final request = await httpClient.postUrl(
        Uri.parse('$base${ApiConstants.resourcesEndpoint}$encodedPath'),
      );
      if (_token != null) request.headers.set('X-Auth', _token!);

      final boundary = '----FormBoundary${DateTime.now().millisecondsSinceEpoch}';
      request.headers.set('Content-Type', 'multipart/form-data; boundary=$boundary');

      final sb = StringBuffer();
      sb.write('--$boundary\r\n');
      sb.write('Content-Disposition: form-data; name="file"; filename="$fileName"\r\n');
      sb.write('Content-Type: application/octet-stream\r\n\r\n');

      final bodyBytes = <int>[];
      bodyBytes.addAll(utf8.encode(sb.toString()));
      bodyBytes.addAll(bytes);
      bodyBytes.addAll(utf8.encode('\r\n--$boundary--\r\n'));

      request.add(bodyBytes);
      final response = await request.close();

      if (response.statusCode != 200 && response.statusCode != 201) {
        final body = await response.transform(utf8.decoder).join();
        throw ApiException(response.statusCode, 'Upload échoué: $body');
      }
    } finally {
      httpClient.close();
    }
  }

  Future<String?> getToken() async => _token;

  Future<String> getRawDownloadUrl(String path) async {
    final base = await _baseUrl;
    final encodedPath = Uri.encodeFull(path);
    return '$base${ApiConstants.rawEndpoint}$encodedPath?auth=$_token';
  }

  Future<ShareLinkModel> createShareLink(
    String path, {
    int? expiresHours,
    String? password,
  }) async {
    final base = await _baseUrl;
    final encodedPath = Uri.encodeFull(path);

    String url = '$base${ApiConstants.shareEndpoint}$encodedPath';
    if (expiresHours != null) {
      url += '?expires=$expiresHours&unit=hours';
    }

    final body = <String, dynamic>{};
    if (expiresHours != null) {
      body['expires'] = expiresHours.toString();
      body['unit'] = 'hours';
    }
    if (password != null && password.isNotEmpty) {
      body['password'] = password;
    }

    final response = await _rawPost(url, body.isNotEmpty ? json.encode(body) : null);
    return ShareLinkModel.fromJson(json.decode(response) as Map<String, dynamic>);
  }

  Future<List<ShareLinkModel>> listShares() async {
    final base = await _baseUrl;
    final response = await _rawGet('$base${ApiConstants.sharesEndpoint}');
    return (json.decode(response) as List<dynamic>)
        .map((e) => ShareLinkModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> deleteShare(String hash) async {
    final base = await _baseUrl;
    await _rawDelete('$base${ApiConstants.shareEndpoint}/$hash');
  }

  Future<String> _rawGet(String url) async {
    final httpClient = HttpClient();
    try {
      final request = await httpClient.getUrl(Uri.parse(url));
      if (_token != null) request.headers.set('X-Auth', _token!);

      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();

      if (response.statusCode >= 400) {
        throw ApiException(response.statusCode, 'GET failed: $body');
      }
      return body;
    } finally {
      httpClient.close();
    }
  }

  Future<String> _rawPost(String url, String? body) async {
    final httpClient = HttpClient();
    try {
      final request = await httpClient.postUrl(Uri.parse(url));
      if (_token != null) request.headers.set('X-Auth', _token!);
      if (body != null) {
        request.headers.set('Content-Type', 'application/json');
        request.write(body);
      }

      final response = await request.close();
      final respBody = await response.transform(utf8.decoder).join();

      if (response.statusCode >= 400) {
        throw ApiException(response.statusCode, 'POST failed: $respBody');
      }
      return respBody;
    } finally {
      httpClient.close();
    }
  }

  Future<void> _rawDelete(String url) async {
    final httpClient = HttpClient();
    try {
      final request = await httpClient.deleteUrl(Uri.parse(url));
      if (_token != null) request.headers.set('X-Auth', _token!);

      final response = await request.close();
      if (response.statusCode >= 400) {
        final body = await response.transform(utf8.decoder).join();
        throw ApiException(response.statusCode, 'DELETE failed: $body');
      }
    } finally {
      httpClient.close();
    }
  }
}

/// Tests d'intégration avec le vrai serveur Filebrowser.
/// Run avec: dart test test/integration/filebrowser_api_integration_test.dart
void main() {
  const serverUrl = 'http://192.168.12.84:8088';
  const username = 'admin';
  const password = 'TestAdmin2024!';

  group('FilebrowserApi — Integration Tests', () {
    late FilebrowserApiTestImpl api;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      api = FilebrowserApiTestImpl();
    });

    group('Auth', () {
      test('login avec identifiants valides retourne sans exception', () async {
        await api.login(serverUrl, username, password);
      });

      test('login avec mauvais mot de passe lance AuthException', () async {
        expect(
          () => api.login(serverUrl, username, 'wrongpassword'),
          throwsA(isA<AuthException>()),
        );
      });

      test('isLoggedIn retourne true après login', () async {
        await api.login(serverUrl, username, password);
        expect(await api.isLoggedIn(), isTrue);
      });

      test('logout efface le token', () async {
        await api.login(serverUrl, username, password);
        await api.logout();
        expect(await api.isLoggedIn(), isFalse);
      });
    });

    group('Resources', () {
      setUp(() async {
        await api.login(serverUrl, username, password);
      });

      test('listDirectory / retourne les dossiers racine', () async {
        final items = await api.listDirectory('/');
        final dirs = items.where((i) => i.isDir).toList();
        expect(dirs.length, greaterThanOrEqualTo(1));
        expect(dirs.map((i) => i.name), contains('code'));
      });

      test('listDirectory /code retourne une liste', () async {
        final items = await api.listDirectory('/code');
        expect(items, isA<List>());
      });

      test('getFileContent sur chemin inexistant lance ApiException', () async {
        expect(
          () => api.getFileContent('/nonexistent_12345.txt'),
          throwsA(isA<ApiException>()),
        );
      });

      test('getRawDownloadUrl contient le token', () async {
        final url = await api.getRawDownloadUrl('/documents/test.txt');
        expect(url, contains('auth='));
        expect(url, contains(serverUrl));
      });

      test('getToken retourne un JWT valide', () async {
        final token = await api.getToken();
        expect(token, isNotNull);
        expect(token, startsWith('eyJ'));
      });
    });

    group('Shares', () {
      setUp(() async {
        await api.login(serverUrl, username, password);
      });

      test('listShares retourne une liste', () async {
        final shares = await api.listShares();
        expect(shares, isA<List>());
      });

      test('createShareLink crée un lien et listShares le contient', () async {
        final share = await api.createShareLink('/documents', expiresHours: 1);
        expect(share.hash, isNotEmpty);
        expect(share.path, equals('/documents'));

        final shares = await api.listShares();
        expect(shares.any((s) => s.hash == share.hash), isTrue);
      });

      test('deleteShare supprime le lien créé', () async {
        final share = await api.createShareLink('/documents', expiresHours: 1);
        await api.deleteShare(share.hash);

        final shares = await api.listShares();
        expect(shares.any((s) => s.hash == share.hash), isFalse);
      });
    });

    group('Upload', () {
      setUp(() async {
        await api.login(serverUrl, username, password);
      });

      test('uploadFile envoie un fichier sans erreur', () async {
        final tempDir = Directory.systemTemp;
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final tempFile = File('${tempDir.path}/integration_test_$timestamp.txt');
        await tempFile.writeAsString('Hello from integration test');

        try {
          await api.uploadFile(
            '/documents/integration_test_$timestamp.txt',
            tempFile.path,
          );
        } finally {
          if (await tempFile.exists()) await tempFile.delete();
        }
      });
    });
  });
}
