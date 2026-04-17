import '../../domain/entities/file_item.dart';

class FileItemModel extends FileItem {
  const FileItemModel({
    required super.name,
    required super.path,
    required super.isDir,
    required super.size,
    required super.extension,
    required super.modified,
    required super.type,
  });

  factory FileItemModel.fromJson(Map<String, dynamic> json) {
    return FileItemModel(
      name: json['name'] as String,
      path: json['path'] as String? ?? '',
      isDir: json['isDir'] as bool? ?? false,
      size: json['size'] as int? ?? 0,
      extension: json['extension'] as String? ?? '',
      modified: DateTime.tryParse(json['modified'] as String? ?? '') ?? DateTime.now(),
      type: json['type'] as String? ?? 'blob',
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'path': path,
    'isDir': isDir,
    'size': size,
    'extension': extension,
    'modified': modified.toIso8601String(),
    'type': type,
  };
}
