import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/api_constants.dart';
import '../../core/errors/exceptions.dart';
import '../../core/utils/debug_log_service.dart';
import '../models/file_item_model.dart';
import '../models/share_link_model.dart';

class FilebrowserApi {
  late final Dio _dio;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  String? _cachedServerUrl;
  VoidCallback? onUnauthorized;

  FilebrowserApi() {
    _dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
    ));
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _secureStorage.read(key: ApiConstants.jwtStorageKey);
        if (token != null) {
          options.headers['X-Auth'] = token;
        }
        DebugLogService.instance.debug(
          '${options.method} ${options.uri}',
          source: 'Dio',
        );
        handler.next(options);
      },
      onResponse: (response, handler) {
        DebugLogService.instance.debug(
          '${response.statusCode} ${response.requestOptions.uri}',
          source: 'Dio',
        );
        handler.next(response);
      },
      onError: (error, handler) {
        DebugLogService.instance.error(
          '${error.response?.statusCode ?? "no_response"} ${error.requestOptions.uri}: ${error.message}',
          source: 'Dio',
        );

        if (error.response?.statusCode == 403 || error.response?.statusCode == 401) {
          onUnauthorized?.call();
          handler.reject(DioException(
            requestOptions: error.requestOptions,
            response: error.response,
            type: error.type,
            error: AuthException('Session expirée'),
          ));
          return;
        }
        handler.next(error);
      },
    ));
  }

  Future<String> get _baseUrl async {
    if (_cachedServerUrl != null) return _cachedServerUrl!;
    final prefs = await SharedPreferences.getInstance();
    final url = prefs.getString(ApiConstants.serverUrlKey);
    if (url == null) throw ApiException(0, 'URL serveur non configurée');
    _cachedServerUrl = url;
    return url;
  }

  void _clearCachedUrl() {
    _cachedServerUrl = null;
  }

  // --- AUTH ---

  Future<void> login(String serverUrl, String username, String password) async {
    DebugLogService.instance.info('login() → $serverUrl user=$username', source: 'API');
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(ApiConstants.serverUrlKey, serverUrl);
      _cachedServerUrl = serverUrl;

      final response = await _dio.post(
        '$serverUrl${ApiConstants.loginEndpoint}',
        data: {'username': username, 'password': password},
      );
      if (response.statusCode == 200) {
        final token = response.data as String;
        await _secureStorage.write(key: ApiConstants.jwtStorageKey, value: token);
        DebugLogService.instance.info('login() → SUCCESS', source: 'API');
      } else {
        DebugLogService.instance.error('login() → HTTP ${response.statusCode}', source: 'API');
        throw AuthException('Identifiants incorrects');
      }
    } on DioException catch (e) {
      DebugLogService.instance.error('login() → FAIL: $e', source: 'API');
      if (e.response?.statusCode == 403 || e.response?.statusCode == 401) {
        throw AuthException('Identifiants incorrects');
      }
      throw NetworkException(e.message ?? 'Erreur réseau');
    }
  }

  Future<void> logout() async {
    DebugLogService.instance.info('logout()', source: 'API');
    await _secureStorage.delete(key: ApiConstants.jwtStorageKey);
    _clearCachedUrl();
  }

  Future<bool> isLoggedIn() async {
    final token = await _secureStorage.read(key: ApiConstants.jwtStorageKey);
    DebugLogService.instance.debug('isLoggedIn() → ${token != null}', source: 'API');
    return token != null;
  }

  // --- FICHIERS ---

  Future<List<FileItemModel>> listDirectory(String path) async {
    DebugLogService.instance.info('listDirectory($path)', source: 'API');
    final base = await _baseUrl;
    // Utilisation de Uri pour une construction plus sûre
    final uri = Uri.parse('$base${ApiConstants.resourcesEndpoint}$path');
    try {
      final response = await _dio.getUri(uri);
      final data = response.data as Map<String, dynamic>;
      final items = (data['items'] as List<dynamic>? ?? [])
          .map((e) => FileItemModel.fromJson(e as Map<String, dynamic>))
          .toList();
      DebugLogService.instance.info('listDirectory($path) → ${items.length} items', source: 'API');
      return items;
    } on DioException catch (e) {
      DebugLogService.instance.error('listDirectory($path) → $e', source: 'API');
      throw ApiException(e.response?.statusCode ?? 0, e.message ?? 'Erreur API');
    }
  }

  Future<String> getFileContent(String path) async {
    DebugLogService.instance.info('getFileContent($path)', source: 'API');
    final base = await _baseUrl;
    final uri = Uri.parse('$base${ApiConstants.rawEndpoint}$path');
    try {
      final response = await _dio.getUri(
        uri,
        options: Options(responseType: ResponseType.plain),
      );
      final content = response.data as String;
      DebugLogService.instance.debug(
        'getFileContent($path) → ${content.length} chars',
        source: 'API',
      );
      return content;
    } on DioException catch (e) {
      DebugLogService.instance.error('getFileContent($path) → $e', source: 'API');
      throw ApiException(e.response?.statusCode ?? 0, e.message ?? 'Erreur API');
    }
  }

  Future<void> uploadFile(
    String remotePath,
    String localFilePath, {
    Function(double progress)? onProgress,
  }) async {
    DebugLogService.instance.info('uploadFile($remotePath, $localFilePath)', source: 'API');
    final base = await _baseUrl;
    final encodedPath = Uri.encodeFull(remotePath);
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(localFilePath),
      });
      await _dio.post(
        '$base${ApiConstants.resourcesEndpoint}$encodedPath',
        data: formData,
        onSendProgress: (sent, total) {
          if (onProgress != null && total > 0) {
            onProgress(sent / total);
          }
        },
      );
      DebugLogService.instance.info('uploadFile($remotePath) → SUCCESS', source: 'API');
    } on DioException catch (e) {
      DebugLogService.instance.error('uploadFile($remotePath) → $e', source: 'API');
      throw ApiException(e.response?.statusCode ?? 0, e.message ?? 'Erreur upload');
    }
  }

  Future<String?> getToken() async {
    final token = await _secureStorage.read(key: ApiConstants.jwtStorageKey);
    DebugLogService.instance.debug('getToken() → ${token != null ? "present" : "null"}', source: 'API');
    return token;
  }

  Future<void> downloadFile(
    String remotePath,
    String localPath, {
    required Function(int sent, int total) onProgress,
  }) async {
    DebugLogService.instance.info('downloadFile($remotePath) → $localPath', source: 'API');
    final base = await _baseUrl;
    final encodedPath = Uri.encodeFull(remotePath);
    try {
      await _dio.download(
        '$base${ApiConstants.rawEndpoint}$encodedPath',
        localPath,
        onReceiveProgress: onProgress,
      );
      DebugLogService.instance.info('downloadFile($remotePath) → SUCCESS', source: 'API');
    } on DioException catch (e) {
      DebugLogService.instance.error('downloadFile($remotePath) → $e', source: 'API');
      throw ApiException(e.response?.statusCode ?? 0, e.message ?? 'Erreur téléchargement');
    }
  }

  // --- PARTAGE ---

  Future<ShareLinkModel> createShareLink(
    String path, {
    int? expiresHours,
    String? password,
  }) async {
    DebugLogService.instance.info(
      'createShareLink($path, expiresHours=$expiresHours, password=${password != null})',
      source: 'API',
    );
    final base = await _baseUrl;
    final encodedPath = Uri.encodeFull(path);
    try {
      String url = '$base${ApiConstants.shareEndpoint}$encodedPath';
      if (expiresHours != null) {
        url += '?expires=$expiresHours&unit=hours';
      }
      final Map<String, dynamic> body = {};
      if (expiresHours != null) {
        body['expires'] = expiresHours.toString();
        body['unit'] = 'hours';
      }
      if (password != null && password.isNotEmpty) {
        body['password'] = password;
      }
      final response = await _dio.post(url, data: body.isNotEmpty ? body : null);
      final share = ShareLinkModel.fromJson(response.data as Map<String, dynamic>);
      DebugLogService.instance.info('createShareLink($path) → hash=${share.hash}', source: 'API');
      return share;
    } on DioException catch (e) {
      DebugLogService.instance.error('createShareLink($path) → $e', source: 'API');
      throw ApiException(e.response?.statusCode ?? 0, e.message ?? 'Erreur partage');
    }
  }

  Future<List<ShareLinkModel>> listShares() async {
    DebugLogService.instance.info('listShares()', source: 'API');
    final base = await _baseUrl;
    try {
      final response = await _dio.get('$base${ApiConstants.sharesEndpoint}');
      final items = (response.data as List<dynamic>? ?? [])
          .map((e) => ShareLinkModel.fromJson(e as Map<String, dynamic>))
          .toList();
      DebugLogService.instance.info('listShares() → ${items.length} shares', source: 'API');
      return items;
    } on DioException catch (e) {
      DebugLogService.instance.error('listShares() → $e', source: 'API');
      throw ApiException(e.response?.statusCode ?? 0, e.message ?? 'Erreur API');
    }
  }

  Future<void> deleteShare(String hash) async {
    DebugLogService.instance.info('deleteShare($hash)', source: 'API');
    final base = await _baseUrl;
    try {
      await _dio.delete('$base${ApiConstants.shareEndpoint}/$hash');
      DebugLogService.instance.info('deleteShare($hash) → SUCCESS', source: 'API');
    } on DioException catch (e) {
      DebugLogService.instance.error('deleteShare($hash) → $e', source: 'API');
      throw ApiException(e.response?.statusCode ?? 0, e.message ?? 'Erreur API');
    }
  }
}
