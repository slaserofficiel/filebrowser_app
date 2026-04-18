import '../../domain/entities/file_item.dart';
import '../../domain/entities/share_link.dart';
import '../../domain/repositories/file_repository.dart';
import '../datasources/filebrowser_api.dart';

class FileRepositoryImpl implements FileRepository {
  final FilebrowserApi _api;

  FileRepositoryImpl(this._api);

  @override
  Future<List<FileItem>> listDirectory(String path) async {
    return await _api.listDirectory(path);
  }

  @override
  Future<String> getFileContent(String path) async {
    return await _api.getFileContent(path);
  }

  @override
  Future<void> uploadFile(String remotePath, String localFilePath, {Function(double p1)? onProgress}) async {
    return await _api.uploadFile(remotePath, localFilePath, onProgress: onProgress);
  }

  @override
  Future<void> downloadFile(String remotePath, String localPath, {required Function(int sent, int total) onProgress}) async {
    await _api.downloadFile(remotePath, localPath, onProgress: onProgress);
  }

  @override
  Future<ShareLink> createShareLink(String path, {int? expiresHours, String? password}) async {
    return await _api.createShareLink(path, expiresHours: expiresHours, password: password);
  }

  @override
  Future<List<ShareLink>> listShares() async {
    return await _api.listShares();
  }

  @override
  Future<void> deleteShare(String hash) async {
    return await _api.deleteShare(hash);
  }
}
