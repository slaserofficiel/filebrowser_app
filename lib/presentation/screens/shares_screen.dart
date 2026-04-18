import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/api_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/errors/exceptions.dart';
import '../../domain/entities/share_link.dart';
import '../providers/file_provider.dart';
import '../widgets/debug_scaffold.dart';
import '../providers/auth_provider.dart';

class SharesScreen extends ConsumerWidget {
  const SharesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shares = ref.watch(sharesProvider);

    return DebugScaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Mes partages', style: TextStyle(color: AppColors.text)),
        iconTheme: const IconThemeData(color: AppColors.text),
      ),
      body: shares.when(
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
        data: (items) => items.isEmpty
            ? const Center(child: Text('Aucun partage actif', style: AppText.bodyMuted))
            : ListView.builder(
                itemCount: items.length,
                itemBuilder: (_, i) => _ShareTile(share: items[i]),
              ),
      ),
    );
  }
}

class _ShareTile extends ConsumerWidget {
  final ShareLink share;
  const _ShareTile({required this.share});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<String>(
      future: _buildShareUrl(),
      builder: (context, snapshot) {
        final url = snapshot.data ?? '';
        return ListTile(
          leading: const Icon(Icons.link, color: AppColors.primary),
          title: Text(share.path, style: AppText.body, overflow: TextOverflow.ellipsis),
          subtitle: Text(
            share.expire != null
                ? 'Expire: ${share.expire!.toLocal().toString().substring(0, 16)}'
                : 'Sans expiration',
            style: AppText.bodyMuted,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.copy, color: AppColors.textMuted, size: 20),
                tooltip: 'Copier le lien',
                onPressed: url.isEmpty ? null : () {
                  Clipboard.setData(ClipboardData(text: url));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('🔗 Lien copié !')),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                tooltip: 'Supprimer',
                onPressed: () async {
                  await ref.read(fileRepositoryProvider).deleteShare(share.hash);
                  ref.invalidate(sharesProvider);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<String> _buildShareUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final base = prefs.getString(ApiConstants.serverUrlKey) ?? '';
    return share.buildUrl(base);
  }
}
