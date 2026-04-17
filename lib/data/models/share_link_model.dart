import '../../domain/entities/share_link.dart';

class ShareLinkModel extends ShareLink {
  const ShareLinkModel({
    required super.hash,
    required super.path,
    required super.isDir,
    super.expire,
  });

  factory ShareLinkModel.fromJson(Map<String, dynamic> json) {
    return ShareLinkModel(
      hash: json['hash'] as String,
      path: json['path'] as String? ?? '',
      isDir: json['isDir'] as bool? ?? false,
      expire: json['expire'] != null
          ? (json['expire'] is int
                  ? DateTime.fromMillisecondsSinceEpoch((json['expire'] as int) * 1000)
                  : DateTime.tryParse(json['expire'] as String)) 
          : null,
    );
  }
}
