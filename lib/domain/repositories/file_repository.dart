import '../entities/file_item.dart';
import '../entities/share_link.dart';

abstract class FileRepository {
  Future<List<FileItem>> listDirectory(String path);
  Future<String> getFileContent(String path);
  Future<void> uploadFile(String remotePath, String localFilePath, {Function(double)? onProgress});
  Future<void> downloadFile(String remotePath, String localPath, {required Function(int sent, int total) onProgress});
  Future<ShareLink> createShareLink(String path, {int? expiresHours, String? password});
  Future<List<ShareLink>> listShares();
  Future<void> deleteShare(String hash);
}
