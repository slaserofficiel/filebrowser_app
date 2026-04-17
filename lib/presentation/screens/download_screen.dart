import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/debug_scaffold.dart';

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
  String? _savedPath;

  @override
  void initState() {
    super.initState();
    _startDownload();
  }

  Future<void> _startDownload() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      _savedPath = '${dir.path}/${widget.fileName}';

      setState(() {
        _status = 'Téléchargement en cours...';
        _error = null;
      });

      final taskId = await FlutterDownloader.enqueue(
        url: widget.downloadUrl,
        headers: {},
        savedDir: dir.path,
        fileName: widget.fileName,
        showNotification: true,
        openFileFromNotification: true,
      );

      FlutterDownloader.registerCallback((id, status, progress) {
        if (id == taskId) {
          setState(() {
            _progress = progress / 100;
            if (status == DownloadTaskStatus.complete.index) {
              _status = 'Terminé';
              _downloaded = true;
            } else if (status == DownloadTaskStatus.failed.index) {
              _status = 'Échec';
              _error = 'Le téléchargement a échoué';
            }
          });
        }
      });
    } catch (e) {
      setState(() {
        _status = 'Erreur';
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return DebugScaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(
          widget.fileName,
          style: const TextStyle(color: AppColors.text, fontSize: 16),
          overflow: TextOverflow.ellipsis,
        ),
        iconTheme: const IconThemeData(color: AppColors.text),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_downloaded) ...[
                const Icon(Icons.check_circle, color: AppColors.success, size: 64),
                const SizedBox(height: 16),
                Text(
                  '✅ ${widget.fileName}',
                  style: const TextStyle(color: AppColors.text, fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Sauvegardé dans Documents',
                  style: AppText.bodyMuted,
                ),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.check),
                  label: const Text('Retour'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.background,
                  ),
                ),
              ] else if (_error != null) ...[
                const Icon(Icons.error_outline, color: AppColors.error, size: 64),
                const SizedBox(height: 16),
                Text(_error!, style: const TextStyle(color: AppColors.error)),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                  child: const Text('Retour'),
                ),
              ] else ...[
                const Icon(Icons.downloading, color: AppColors.primary, size: 64),
                const SizedBox(height: 24),
                Text(
                  widget.fileName,
                  style: const TextStyle(color: AppColors.text, fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: 200,
                  child: LinearProgressIndicator(
                    value: _progress,
                    backgroundColor: AppColors.surfaceAlt,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(_status, style: AppText.bodyMuted),
                const SizedBox(height: 8),
                Text(
                  '${(_progress * 100).toStringAsFixed(0)}%',
                  style: const TextStyle(color: AppColors.primary, fontSize: 24),
                ),
                const SizedBox(height: 32),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Annuler', style: AppText.bodyMuted),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}