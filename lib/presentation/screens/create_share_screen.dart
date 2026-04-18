import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/file_provider.dart';
import '../widgets/debug_scaffold.dart';

class CreateShareScreen extends ConsumerStatefulWidget {
  final String path;
  const CreateShareScreen({super.key, required this.path});

  @override
  ConsumerState<CreateShareScreen> createState() => _CreateShareScreenState();
}

class _CreateShareScreenState extends ConsumerState<CreateShareScreen> {
  final _passCtrl = TextEditingController();
  int? _expiresHours;
  bool _isLoading = false;
  String? _error;

  final List<Map<String, dynamic>> _expiryOptions = [
    {'label': 'Jamais', 'value': null},
    {'label': '1 heure', 'value': 1},
    {'label': '6 heures', 'value': 6},
    {'label': '1 jour', 'value': 24},
    {'label': '7 jours', 'value': 168},
  ];

  Future<void> _createShare() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final repo = ref.read(fileRepositoryProvider);
      final share = await repo.createShareLink(
        widget.path,
        expiresHours: _expiresHours,
        password: _passCtrl.text.isEmpty ? null : _passCtrl.text,
      );

      if (!mounted) return;

      ref.invalidate(sharesProvider);

      // Récupérer l'URL du serveur pour construire le lien complet
      final prefs = await SharedPreferences.getInstance();
      final serverUrl = prefs.getString('server_url') ?? '';
      final fullLink = '$serverUrl/share/${share.hash}';

      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Lien créé !', style: TextStyle(color: AppColors.text)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Le lien de partage est prêt :', style: TextStyle(color: AppColors.textMuted)),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(fullLink, style: AppText.mono.copyWith(fontSize: 12)),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: fullLink));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Lien copié dans le presse-papier')),
                    );
                  },
                  icon: const Icon(Icons.copy),
                  label: const Text('Copier le lien'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.background,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                context.pop(); // Return to browser
              },
              child: const Text('Fermer'),
            ),
          ],
        ),
      );
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DebugScaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Partager', style: TextStyle(color: AppColors.text)),
        backgroundColor: AppColors.surface,
        iconTheme: const IconThemeData(color: AppColors.text),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Fichier / Dossier :', style: AppText.bodyMuted),
            const SizedBox(height: 4),
            Text(widget.path, style: AppText.title),
            const SizedBox(height: 32),

            const Text('Expiration', style: TextStyle(color: AppColors.text, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: _expiryOptions.map((opt) {
                final isSelected = _expiresHours == opt['value'];
                return ChoiceChip(
                  label: Text(opt['label']),
                  selected: isSelected,
                  onSelected: (val) => setState(() => _expiresHours = val ? opt['value'] : null),
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.surfaceAlt,
                  labelStyle: TextStyle(color: isSelected ? AppColors.background : AppColors.text),
                );
              }).toList(),
            ),

            const SizedBox(height: 32),
            const Text('Mot de passe (optionnel)', style: TextStyle(color: AppColors.text, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              controller: _passCtrl,
              obscureText: true,
              style: const TextStyle(color: AppColors.text),
              decoration: InputDecoration(
                hintText: 'Laisser vide pour aucun',
                hintStyle: const TextStyle(color: AppColors.textMuted),
                filled: true,
                fillColor: AppColors.surfaceAlt,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              ),
            ),

            if (_error != null) ...[
              const SizedBox(height: 24),
              Text(_error!, style: const TextStyle(color: AppColors.error)),
            ],

            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _createShare,
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: AppColors.background),
                child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Générer le lien', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
