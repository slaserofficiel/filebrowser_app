import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:open_file/open_file.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/debug_scaffold.dart';
import '../providers/auth_provider.dart';
import '../../core/utils/debug_log_service.dart';

class DownloadScreen extends ConsumerStatefulWidget {
  final String filePath;
  final String fileName;
  final String downloadUrl;

  const DownloadScreen({
    super.key,
    required this.filePath,
    required this.fileName,
    required this.downloadUrl,
  });

  @override
  ConsumerState<DownloadScreen> createState() => _DownloadScreenState();
}

class _DownloadScreenState extends ConsumerState<DownloadScreen> {
  double _progress = 0.0;
  String _status = 'Initialisation...';
  bool _downloaded = false;
  String? _error;
  String? _localFilePath;

  @override
  void initState() {
    super.initState();
    _startDownload();
  }

  Future<void> _startDownload() async {
    DebugLogService.instance.info('Démarrage téléchargement (Dio) : ${widget.fileName}', source: 'Download');
    try {
      if (Platform.isAndroid) {
        await Permission.storage.request();
        await Permission.manageExternalStorage.request();
      }

      final repo = ref.read(fileRepositoryProvider);

      Directory? dir;
      if (Platform.isAndroid) {
        // Pour Android, on privilégie le dossier Downloads public
        dir = Directory('/storage/emulated/0/Download');
        if (!await dir.exists()) {
          dir = await getExternalStorageDirectory();
        }
      } else {
        dir = await getApplicationDocumentsDirectory();
      }

      final savePath = '${dir!.path}/${widget.fileName}';
      _localFilePath = savePath;

      setState(() {
        _status = 'Téléchargement en cours...';
        _error = null;
      });

      await repo.downloadFile(
        widget.filePath,
        savePath,
        onProgress: (sent, total) {
          if (total > 0 && mounted) {
            setState(() {
              _progress = sent / total;
            });
          }
        },
      );

      setState(() {
        _status = 'Terminé';
        _downloaded = true;
        _progress = 1.0;
      });
      DebugLogService.instance.info('Téléchargement réussi : $savePath', source: 'Download');

    } catch (e) {
      DebugLogService.instance.error('Erreur téléchargement : $e', source: 'Download');
      setState(() {
        _status = 'Échec';
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return DebugScaffold(
      appBar: AppBar(
        title: Text(widget.fileName),
        backgroundColor: AppColors.surface,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _downloaded ? Icons.check_circle : (_error != null ? Icons.error : Icons.download_for_offline),
              size: 80,
              color: _downloaded ? AppColors.primary : (_error != null ? AppColors.error : AppColors.primary.withOpacity(0.5)),
            ),
            const SizedBox(height: 24),
            Text(widget.fileName, style: AppText.body.copyWith(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            const Divider(color: AppColors.surfaceAlt),
            const SizedBox(height: 8),
            Text(_status, style: AppText.bodyMuted),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: _progress,
              backgroundColor: AppColors.surfaceAlt,
              color: AppColors.primary,
            ),
            const SizedBox(height: 8),
            Text('${(_progress * 100).toInt()}%', style: AppText.body.copyWith(fontWeight: FontWeight.bold)),
            if (_error != null) ...[
              const SizedBox(height: 24),
              Text(_error!, style: const TextStyle(color: AppColors.error), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _startDownload, child: const Text('Réessayer')),
            ],
            if (_downloaded) ...[
              const SizedBox(height: 32),
              ElevatedButton.icon(
                icon: const Icon(Icons.open_in_new),
                label: const Text('Ouvrir le fichier'),
                onPressed: () {
                  if (_localFilePath != null) OpenFile.open(_localFilePath);
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              ),
              const SizedBox(height: 12),
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Retour')),
            ],
            if (!_downloaded && _error == null) ...[
              const SizedBox(height: 32),
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
            ]
          ],
        ),
      ),
    );
  }
}
