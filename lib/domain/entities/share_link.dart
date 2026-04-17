class ShareLink {
  final String hash;
  final String path;
  final bool isDir;
  final DateTime? expire;

  const ShareLink({
    required this.hash,
    required this.path,
    required this.isDir,
    this.expire,
  });

  String buildUrl(String baseUrl) => '$baseUrl/share/$hash';
}
