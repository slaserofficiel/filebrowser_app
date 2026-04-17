/// Utilities pures pour les fichiers — aucun import Flutter

class FileUtils {
  FileUtils._();

  static const _textExtensions = [
    'txt', 'md', 'json', 'yaml', 'yml', 'toml', 'ini', 'cfg', 'conf',
    'sh', 'bash', 'py', 'js', 'ts', 'dart', 'go', 'rs', 'c', 'cpp',
    'h', 'java', 'kt', 'swift', 'html', 'css', 'xml', 'csv', 'log',
  ];

  static const _imageExtensions = ['jpg', 'jpeg', 'png', 'gif', 'webp', 'svg'];
  static const _videoExtensions = ['mp4', 'mkv', 'avi', 'mov'];
  static const _audioExtensions = ['mp3', 'ogg', 'wav', 'flac'];
  static const _archiveExtensions = ['zip', 'tar', 'gz', '7z', 'rar'];

  static bool isTextFile(String extension) =>
      _textExtensions.contains(extension.toLowerCase().replaceAll('.', ''));

  static String formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  static String fileIcon(String extension, bool isDir) {
    if (isDir) return '📁';
    final ext = extension.toLowerCase().replaceAll('.', '');
    if (isTextFile(ext)) return '📄';
    if (_imageExtensions.contains(ext)) return '🖼️';
    if (_videoExtensions.contains(ext)) return '🎬';
    if (_audioExtensions.contains(ext)) return '🎵';
    if (_archiveExtensions.contains(ext)) return '📦';
    if (ext == 'pdf') return '📕';
    return '📎';
  }
}
