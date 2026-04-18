import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:filebrowser_app/core/theme/app_theme.dart';
import 'package:filebrowser_app/presentation/providers/file_provider.dart';
import 'package:filebrowser_app/presentation/providers/auth_provider.dart';

class UploadFab extends ConsumerWidget {
  final String currentPath;
  const UploadFab({super.key, required this.currentPath});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uploadState = ref.watch(uploadProvider);

    if (uploadState.isUploading) {
      return FloatingActionButton.extended(
        onPressed: null,
        backgroundColor: AppColors.surfaceAlt,
        icon: const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
        ),
        label: Text(
          '${(uploadState.progress * 100).toStringAsFixed(0)}%',
          style: const TextStyle(color: AppColors.text),
        ),
      );
    }

    if (uploadState.isError) {
      return FloatingActionButton(
        backgroundColor: AppColors.error,
        foregroundColor: AppColors.text,
        tooltip: uploadState.errorMessage,
        onPressed: null,
        child: const Icon(Icons.error),
      );
    }

    return FloatingActionButton(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.background,
      onPressed: () => _pickAndUpload(context, ref),
      child: const Icon(Icons.upload_file),
    );
  }

  Future<void> _pickAndUpload(BuildContext context, WidgetRef ref) async {
    final result = await FilePicker.platform.pickFiles();
    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;
    if (file.path == null) return;

    final remotePath = currentPath == '/' ? '/${file.name}' : '$currentPath/${file.name}';
    final repo = ref.read(fileRepositoryProvider);
    ref.read(uploadProvider.notifier).startUpload();

    try {
      await repo.uploadFile(
        remotePath,
        file.path!,
        onProgress: (p) => ref.read(uploadProvider.notifier).updateProgress(p),
      );
      ref.read(uploadProvider.notifier).setSuccess();
      ref.invalidate(fileListProvider(currentPath));

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('✅ ${file.name} uploadé'),
          backgroundColor: AppColors.success,
          duration: const Duration(seconds: 2),
        ));
        Future.delayed(const Duration(seconds: 2), () => ref.read(uploadProvider.notifier).reset());
      }
    } catch (e) {
      ref.read(uploadProvider.notifier).setError(e.toString());
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('❌ Erreur upload : $e'),
          backgroundColor: AppColors.error,
          action: SnackBarAction(
            label: 'Réessayer',
            textColor: AppColors.text,
            onPressed: () => _pickAndUpload(context, ref),
          ),
        ));
      }
    }
  }
}