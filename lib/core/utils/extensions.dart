/// Extensions Dart pures pour les types de base.
/// Aucun import Flutter — compatible avec les tests unitaires.

/// "toto.txt" → "txt"
extension StringExt on String {
  String get extension => contains('.') ? split('.').last : '';

  /// "/a/b/c.txt" → "c.txt"
  String get fileName => split('/').where((s) => s.isNotEmpty).lastOrNull ?? this;

  /// "/a/b/c.txt" → "/a/b"
  String get dirPath {
    final lastSep = lastIndexOf('/');
    return lastSep <= 0 ? '/' : substring(0, lastSep);
  }
}

/// 1024 → "1 KB", 1048576 → "1 MB"
extension IntExt on int {
  String get formattedSize {
    if (this < 1024) return '$this B';
    if (this < 1024 * 1024) return '${(this / 1024).toStringAsFixed(1)} KB';
    if (this < 1024 * 1024 * 1024) return '${(this / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(this / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}
