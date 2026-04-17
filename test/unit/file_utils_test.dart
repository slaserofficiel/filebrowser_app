import 'package:flutter_test/flutter_test.dart';
import 'package:filebrowser_app/core/utils/file_utils.dart';

void main() {
  group('FileUtils.formatSize', () {
    test('0 bytes', () {
      expect(FileUtils.formatSize(0), '0 B');
    });

    test('500 bytes', () {
      expect(FileUtils.formatSize(500), '500 B');
    });

    test('1 KB', () {
      expect(FileUtils.formatSize(1024), '1.0 KB');
    });

    test('1.5 MB', () {
      expect(FileUtils.formatSize(1024 * 1024 + 512 * 1024), '1.5 MB');
    });

    test('2 GB', () {
      expect(FileUtils.formatSize(2 * 1024 * 1024 * 1024), '2.0 GB');
    });
  });

  group('FileUtils.isTextFile', () {
    test('.txt est un fichier texte', () {
      expect(FileUtils.isTextFile('.txt'), isTrue);
    });

    test('.md est un fichier texte', () {
      expect(FileUtils.isTextFile('.md'), isTrue);
    });

    test('.py est un fichier texte', () {
      expect(FileUtils.isTextFile('.py'), isTrue);
    });

    test('.dart est un fichier texte', () {
      expect(FileUtils.isTextFile('.dart'), isTrue);
    });

    test('.json est un fichier texte', () {
      expect(FileUtils.isTextFile('.json'), isTrue);
    });

    test('.yaml est un fichier texte', () {
      expect(FileUtils.isTextFile('.yaml'), isTrue);
    });

    test('.jpg n est pas un fichier texte', () {
      expect(FileUtils.isTextFile('.jpg'), isFalse);
    });

    test('.mp4 n est pas un fichier texte', () {
      expect(FileUtils.isTextFile('.mp4'), isFalse);
    });

    test('.zip n est pas un fichier texte', () {
      expect(FileUtils.isTextFile('.zip'), isFalse);
    });

    test('sans point fonctionne aussi', () {
      expect(FileUtils.isTextFile('txt'), isTrue);
      expect(FileUtils.isTextFile('md'), isTrue);
    });

    test('insensible à la casse', () {
      expect(FileUtils.isTextFile('.TXT'), isTrue);
      expect(FileUtils.isTextFile('.Md'), isTrue);
    });
  });

  group('FileUtils.fileIcon', () {
    test('dossier retourne 📁', () {
      expect(FileUtils.fileIcon('', true), '📁');
    });

    test('fichier texte retourne 📄', () {
      expect(FileUtils.fileIcon('.txt', false), '📄');
      expect(FileUtils.fileIcon('.md', false), '📄');
      expect(FileUtils.fileIcon('.dart', false), '📄');
    });

    test('image retourne 🖼️', () {
      expect(FileUtils.fileIcon('.jpg', false), '🖼️');
      expect(FileUtils.fileIcon('.png', false), '🖼️');
      expect(FileUtils.fileIcon('.webp', false), '🖼️');
    });

    test('vidéo retourne 🎬', () {
      expect(FileUtils.fileIcon('.mp4', false), '🎬');
      expect(FileUtils.fileIcon('.mkv', false), '🎬');
    });

    test('audio retourne 🎵', () {
      expect(FileUtils.fileIcon('.mp3', false), '🎵');
      expect(FileUtils.fileIcon('.wav', false), '🎵');
    });

    test('archive retourne 📦', () {
      expect(FileUtils.fileIcon('.zip', false), '📦');
      expect(FileUtils.fileIcon('.tar', false), '📦');
      expect(FileUtils.fileIcon('.gz', false), '📦');
    });

    test('fichier inconnu retourne 📎', () {
      expect(FileUtils.fileIcon('.xyz', false), '📎');
      expect(FileUtils.fileIcon('.unknown', false), '📎');
    });
  });
}