import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/file_item.dart';
import '../../domain/entities/share_link.dart';
import '../../core/utils/debug_log_service.dart';
import '../providers/auth_provider.dart';
import '../../core/errors/exceptions.dart';

// --- Providers ---

final currentPathProvider = StateProvider<String>((ref) => '/');

final fileListProvider = FutureProvider.family<List<FileItem>, String>((ref, path) async {
  DebugLogService.instance.debug('fileListProvider($path) → loading', source: 'Provider');
  final repo = ref.read(fileRepositoryProvider);
  try {
    final result = await repo.listDirectory(path);
    DebugLogService.instance.info('fileListProvider($path) → ${result.length} items', source: 'Provider');
    return result;
  } on AuthException {
    DebugLogService.instance.warning('fileListProvider($path) → AuthException, logout', source: 'Provider');
    ref.read(authProvider.notifier).logout();
    rethrow;
  }
});

final fileContentProvider = FutureProvider.family<String, String>((ref, path) async {
  final repo = ref.read(fileRepositoryProvider);
  try {
    return await repo.getFileContent(path);
  } on AuthException {
    ref.read(authProvider.notifier).logout();
    rethrow;
  }
});

final sharesProvider = FutureProvider<List<ShareLink>>((ref) async {
  final repo = ref.read(fileRepositoryProvider);
  try {
    return await repo.listShares();
  } on AuthException {
    ref.read(authProvider.notifier).logout();
    rethrow;
  }
});

// --- Upload State ---

enum UploadStatus { idle, uploading, success, error }

/// État d'upload — immutable avec helpers
class UploadState {
  final UploadStatus status;
  final double progress;
  final String? errorMessage;

  const UploadState({
    this.status = UploadStatus.idle,
    this.progress = 0.0,
    this.errorMessage,
  });

  bool get isUploading => status == UploadStatus.uploading;
  bool get isError     => status == UploadStatus.error;
  bool get isSuccess   => status == UploadStatus.success;
  bool get isIdle      => status == UploadStatus.idle;

  UploadState copyWith({UploadStatus? status, double? progress, String? errorMessage}) =>
      UploadState(
        status: status ?? this.status,
        progress: progress ?? this.progress,
        errorMessage: errorMessage,
      );
}

class UploadNotifier extends StateNotifier<UploadState> {
  UploadNotifier() : super(const UploadState());

  void startUpload()       => state = state.copyWith(status: UploadStatus.uploading, progress: 0.0);
  void updateProgress(double p) => state = state.copyWith(status: UploadStatus.uploading, progress: p);
  void setSuccess()        => state = state.copyWith(status: UploadStatus.success, progress: 1.0);
  void setError(String msg) => state = state.copyWith(status: UploadStatus.error, errorMessage: msg);
  void reset()             => state = const UploadState();
}

final uploadProvider = StateNotifierProvider<UploadNotifier, UploadState>((ref) => UploadNotifier());
