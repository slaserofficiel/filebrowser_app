class FileItem {
  final String name;
  final String path;
  final bool isDir;
  final int size;
  final String extension;
  final DateTime modified;
  final String type; // 'text', 'image', 'video', 'blob', 'directory'

  const FileItem({
    required this.name,
    required this.path,
    required this.isDir,
    required this.size,
    required this.extension,
    required this.modified,
    required this.type,
  });
}
