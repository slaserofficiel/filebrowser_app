import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/file_utils.dart';
import '../../core/errors/exceptions.dart';
import '../../domain/entities/file_item.dart';
import '../providers/file_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/upload_fab.dart';
import '../widgets/debug_scaffold.dart';

class FileBrowserScreen extends ConsumerWidget {
  final String path;
  const FileBrowserScreen({super.key, required this.path});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fileList = ref.watch(fileListProvider(path));
    final segments = path.split('/').where((s) => s.isNotEmpty).toList();

    return DebugScaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('FilebrowserApp', style: TextStyle(color: AppColors.text)),
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: AppColors.textMuted),
            tooltip: 'Mes partages',
            onPressed: () => context.push('/shares'),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.textMuted),
            tooltip: 'Déconnexion',
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(40),
          child: _buildBreadcrumb(context, segments),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(fileListProvider(path).future),
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        child: fileList.when(
          loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
          error: (err, _) => _ErrorView(err: err, path: path),
          data: (items) => items.isEmpty
              ? ListView(
                  children: const [
                    SizedBox(height: 100),
                    Center(child: Text('Dossier vide', style: AppText.bodyMuted)),
                  ],
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: items.length,
                  itemBuilder: (ctx, i) => _FileListTile(item: items[i]),
                ),
        ),
      ),
      floatingActionButton: UploadFab(currentPath: path),
    );
  }

  Widget _buildBreadcrumb(BuildContext context, List<String> segments) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          GestureDetector(onTap: () => context.go('/browse/'), child: const Text('🏠', style: TextStyle(fontSize: 16))),
          ...segments.asMap().entries.map((entry) {
            final idx = entry.key;
            final seg = entry.value;
            final segPath = '/${segments.sublist(0, idx + 1).join('/')}';
            return Row(
              children: [
                const Text(' / ', style: TextStyle(color: AppColors.textMuted)),
                GestureDetector(
                  onTap: () => context.go('/browse$segPath'),
                  child: Text(seg, style: TextStyle(
                    color: idx == segments.length - 1 ? AppColors.primary : AppColors.textMuted,
                    fontWeight: idx == segments.length - 1 ? FontWeight.w600 : FontWeight.normal,
                  )),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _ErrorView extends ConsumerWidget {
  final Object err;
  final String path;
  const _ErrorView({required this.err, required this.path});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (err is AuthException) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(authProvider.notifier).logout();
        context.go('/login');
      });
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_clock, color: AppColors.warning, size: 48),
            SizedBox(height: 12),
            Text('Session expirée, redirection...', style: TextStyle(color: AppColors.warning)),
          ],
        ),
      );
    }
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 48),
          const SizedBox(height: 12),
          Text(err.toString(), style: const TextStyle(color: AppColors.error)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => ref.invalidate(fileListProvider(path)),
            child: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }
}

class _FileListTile extends ConsumerWidget {
  final FileItem item;
  const _FileListTile({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      leading: Text(FileUtils.fileIcon(item.extension, item.isDir), style: const TextStyle(fontSize: 24)),
      title: Text(item.name, style: AppText.body),
      subtitle: Text(item.isDir ? 'Dossier' : FileUtils.formatSize(item.size), style: AppText.bodyMuted),
      trailing: item.isDir
          ? const Icon(Icons.chevron_right, color: AppColors.textMuted)
          : PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: AppColors.textMuted),
              color: AppColors.surfaceAlt,
              onSelected: (action) => _handleAction(context, ref, action),
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'download', child: Text('⬇️ Télécharger', style: TextStyle(color: AppColors.text))),
                const PopupMenuItem(value: 'share', child: Text('🔗 Partager', style: TextStyle(color: AppColors.text))),
                if (FileUtils.isTextFile(item.extension))
                  const PopupMenuItem(value: 'view', child: Text('👁️ Voir', style: TextStyle(color: AppColors.text))),
              ],
            ),
      onTap: () {
        if (item.isDir) {
          // Utilise GoRouter pour naviguer vers le nouveau chemin
          // On s'assure que le chemin commence par /
          final newPath = item.path.startsWith('/') ? item.path : '/${item.path}';
          context.push('/browse$newPath');
        } else if (FileUtils.isTextFile(item.extension)) {
          final newPath = item.path.startsWith('/') ? item.path : '/${item.path}';
          context.push('/view$newPath');
        }
      },
    );
  }

  void _handleAction(BuildContext context, WidgetRef ref, String action) async {
    if (action == 'download') {
      if (context.mounted) context.push('/download${item.path}', extra: {'fileName': item.name, 'downloadUrl': ''});
    } else if (action == 'share') {
      context.push('/share${item.path}');
    } else if (action == 'view') {
      context.push('/view${item.path}');
    }
  }
}
