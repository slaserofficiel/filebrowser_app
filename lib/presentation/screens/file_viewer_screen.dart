import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/errors/exceptions.dart';
import '../providers/file_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/debug_scaffold.dart';

class FileViewerScreen extends ConsumerWidget {
  final String path;
  const FileViewerScreen({super.key, required this.path});
  String get _fileName => path.split('/').last;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(fileContentProvider(path));

    return DebugScaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(_fileName, style: const TextStyle(color: AppColors.text, fontSize: 16)),
        iconTheme: const IconThemeData(color: AppColors.text),
      ),
      body: content.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (err, _) {
          if (err is AuthException) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ref.read(authProvider.notifier).logout();
              context.go('/login');
            });
            return const Center(child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_clock, color: AppColors.warning, size: 48),
                SizedBox(height: 12),
                Text('Session expirée, redirection...', style: TextStyle(color: AppColors.warning)),
              ],
            ));
          }
          return Center(child: Text(err.toString(), style: const TextStyle(color: AppColors.error)));
        },
        data: (text) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: SelectableText(text, style: AppText.mono),
        ),
      ),
    );
  }
}
