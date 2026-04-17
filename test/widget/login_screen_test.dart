import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:filebrowser_app/data/datasources/filebrowser_api.dart';
import 'package:filebrowser_app/presentation/providers/auth_provider.dart';
import 'package:filebrowser_app/presentation/screens/login_screen.dart';

void main() {
  // Mock API qui ne touche pas aux platform channels
  final mockApi = _MockApi();

  group('LoginScreen widget tests', () {
    testWidgets('affiche les 3 champs de formulaire', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [apiProvider.overrideWith((ref) => mockApi)],
          child: const MaterialApp(home: LoginScreen()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.widgetWithText(TextFormField, 'URL du serveur'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Utilisateur'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Mot de passe'), findsOneWidget);
    });

    testWidgets('affiche le bouton Se connecter', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [apiProvider.overrideWith((ref) => mockApi)],
          child: const MaterialApp(home: LoginScreen()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Se connecter'), findsOneWidget);
    });

    testWidgets('icone folder_open est affichée', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [apiProvider.overrideWith((ref) => mockApi)],
          child: const MaterialApp(home: LoginScreen()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byIcon(Icons.folder_open), findsOneWidget);
    });

    testWidgets('titre FilebrowserApp est affiché', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [apiProvider.overrideWith((ref) => mockApi)],
          child: const MaterialApp(home: LoginScreen()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('FilebrowserApp'), findsOneWidget);
    });

    testWidgets('validation URL sans http affiche erreur', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [apiProvider.overrideWith((ref) => mockApi)],
          child: const MaterialApp(home: LoginScreen()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      final urlField = find.widgetWithText(TextFormField, 'URL du serveur');
      await tester.enterText(urlField, '192.168.1.100:8088');
      await tester.pump();

      await tester.tap(find.text('Se connecter'));
      await tester.pump();

      expect(find.text('URL invalide (http/https)'), findsOneWidget);
    });

    testWidgets('validation champs vides affiche erreurs', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [apiProvider.overrideWith((ref) => mockApi)],
          child: const MaterialApp(home: LoginScreen()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.text('Se connecter'));
      await tester.pump();

      expect(find.text('URL requise'), findsOneWidget);
    });
  });
}

class _MockApi extends FilebrowserApi {
  @override
  Future<bool> isLoggedIn() async => false;
}