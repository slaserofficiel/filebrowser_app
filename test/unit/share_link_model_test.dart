import 'package:flutter_test/flutter_test.dart';
import 'package:filebrowser_app/data/models/share_link_model.dart';

void main() {
  group('ShareLinkModel.fromJson', () {
    test('parse avec expire', () {
      final json = {
        'hash': 'abc123def',
        'path': '/documents/report.pdf',
        'isDir': false,
        'expire': '2026-04-20T23:59:00Z',
      };

      final share = ShareLinkModel.fromJson(json);

      expect(share.hash, 'abc123def');
      expect(share.path, '/documents/report.pdf');
      expect(share.isDir, isFalse);
      expect(share.expire, isNotNull);
      expect(share.expire!.year, 2026);
      expect(share.expire!.month, 4);
    });

    test('parse sans expire (null)', () {
      final json = {
        'hash': 'xyz789',
        'path': '/backup.zip',
        'isDir': false,
      };

      final share = ShareLinkModel.fromJson(json);

      expect(share.hash, 'xyz789');
      expect(share.path, '/backup.zip');
      expect(share.isDir, isFalse);
      expect(share.expire, isNull);
    });

    test('parse dossier', () {
      final json = {
        'hash': 'folderhash',
        'path': '/shared-folder/',
        'isDir': true,
      };

      final share = ShareLinkModel.fromJson(json);

      expect(share.isDir, isTrue);
    });
  });

  group('ShareLink.buildUrl', () {
    test('construit URL correcte', () {
      const share = ShareLinkModel(
        hash: 'monhash123',
        path: '/fichier.txt',
        isDir: false,
      );

      final url = share.buildUrl('http://192.168.1.100:8088');

      expect(url, 'http://192.168.1.100:8088/share/monhash123');
    });

    test('URL sans trailing slash du baseUrl', () {
      const share = ShareLinkModel(
        hash: 'hash456',
        path: '/docs/readme.md',
        isDir: true,
      );

      final url = share.buildUrl('http://server.local');

      expect(url, 'http://server.local/share/hash456');
    });
  });
}