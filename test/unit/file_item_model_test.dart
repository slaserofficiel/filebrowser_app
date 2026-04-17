import 'package:flutter_test/flutter_test.dart';
import 'package:filebrowser_app/data/models/file_item_model.dart';

void main() {
  group('FileItemModel.fromJson', () {
    test('parse données complètes', () {
      final json = {
        'name': 'readme.md',
        'path': '/documents/readme.md',
        'isDir': false,
        'size': 2048,
        'extension': '.md',
        'modified': '2026-04-17T10:30:00Z',
        'type': 'text',
      };

      final item = FileItemModel.fromJson(json);

      expect(item.name, 'readme.md');
      expect(item.path, '/documents/readme.md');
      expect(item.isDir, isFalse);
      expect(item.size, 2048);
      expect(item.extension, '.md');
      expect(item.type, 'text');
    });

    test('champs manquants utilisent valeurs par défaut', () {
      final json = <String, dynamic>{
        'name': 'test.txt',
      };

      final item = FileItemModel.fromJson(json);

      expect(item.name, 'test.txt');
      expect(item.path, '');
      expect(item.isDir, isFalse);
      expect(item.size, 0);
      expect(item.extension, '');
      expect(item.type, 'blob');
    });

    test('modified parse la date correctement', () {
      final json = {
        'name': 'file.txt',
        'modified': '2026-04-17T14:22:00Z',
      };

      final item = FileItemModel.fromJson(json);
      expect(item.modified.year, 2026);
      expect(item.modified.month, 4);
      expect(item.modified.day, 17);
    });
  });

  group('FileItemModel.toJson', () {
    test('toJson fait un round-trip correct', () {
      final original = FileItemModel(
        name: 'data.json',
        path: '/code/data.json',
        isDir: false,
        size: 1024,
        extension: '.json',
        modified: DateTime.utc(2026, 4, 17, 12, 0),
        type: 'text',
      );

      final json = original.toJson();
      final restored = FileItemModel.fromJson(json);

      expect(restored.name, original.name);
      expect(restored.path, original.path);
      expect(restored.isDir, original.isDir);
      expect(restored.size, original.size);
      expect(restored.extension, original.extension);
      expect(restored.type, original.type);
    });

    test('toJson contient toutes les clés', () {
      final item = FileItemModel(
        name: 'test.txt',
        path: '/test.txt',
        isDir: false,
        size: 100,
        extension: '.txt',
        modified: DateTime.utc(2026, 1, 1),
        type: 'text',
      );

      final json = item.toJson();
      expect(json.containsKey('name'), isTrue);
      expect(json.containsKey('path'), isTrue);
      expect(json.containsKey('isDir'), isTrue);
      expect(json.containsKey('size'), isTrue);
      expect(json.containsKey('extension'), isTrue);
      expect(json.containsKey('modified'), isTrue);
      expect(json.containsKey('type'), isTrue);
    });
  });
}