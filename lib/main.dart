import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/file_browser_screen.dart';
import 'presentation/screens/file_viewer_screen.dart';
import 'presentation/screens/shares_screen.dart';
import 'presentation/screens/download_screen.dart';
import 'presentation/screens/create_share_screen.dart';
import 'presentation/screens/lock_screen.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const ProviderScope(child: FilebrowserApp()));
}

class FilebrowserApp extends ConsumerWidget {
  const FilebrowserApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    // Only build router once auth is resolved (not loading)
    if (authState.isLoading) {
      return MaterialApp(
        home: Scaffold(
          backgroundColor: AppColors.background,
          body: Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        ),
      );
    }

    // Show LockScreen if state is locked
    if (authState.value == AuthStatus.locked) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const LockScreen(),
      );
    }

    final isAuthenticated = authState.value == AuthStatus.authenticated;

    final router = GoRouter(
      initialLocation: '/browse',
      redirect: (context, state) {
        final loc = state.matchedLocation;
        final isLoginRoute = loc == '/login';

        // Not authenticated → go to login (except already on login)
        if (!isAuthenticated && !isLoginRoute) return '/login';
        // Authenticated + on login → go to browse
        if (isAuthenticated && isLoginRoute) return '/browse';
        // All good: let routing proceed
        return null;
      },
      routes: [
        // Root → browse
        GoRoute(path: '/', redirect: (_, __) => '/browse'),
        // Explicit browse
        GoRoute(
          path: '/browse',
          builder: (_, __) => const FileBrowserScreen(path: '/'),
        ),
        // Login
        GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
        // Browse with sub-path
        GoRoute(
          path: '/browse/:path(.*)',
          builder: (_, state) {
            final rawPath = state.pathParameters['path'] ?? '';
            final path = rawPath.isEmpty ? '/' : '/$rawPath';
            return FileBrowserScreen(path: path);
          },
        ),
        // View file
        GoRoute(
          path: '/view/:path(.*)',
          builder: (_, state) {
            final rawPath = state.pathParameters['path'] ?? '';
            final path = '/$rawPath';
            return FileViewerScreen(path: path);
          },
        ),
        // Shares
        GoRoute(path: '/shares', builder: (_, __) => const SharesScreen()),
        // Create Share
        GoRoute(
          path: '/share/:path(.*)',
          builder: (_, state) {
            final rawPath = state.pathParameters['path'] ?? '';
            final path = '/$rawPath';
            return CreateShareScreen(path: path);
          },
        ),
        // Download
        GoRoute(
          path: '/download/:path(.*)',
          builder: (_, state) {
            final rawPath = state.pathParameters['path'] ?? '';
            final path = '/$rawPath';
            final extra = state.extra as Map<String, dynamic>? ?? {};
            return DownloadScreen(
              filePath: path,
              fileName: extra['fileName'] as String? ?? path.split('/').last,
              downloadUrl: extra['downloadUrl'] as String? ?? '',
            );
          },
        ),
      ],
      errorBuilder: (_, state) => Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, color: AppColors.error, size: 48),
              const SizedBox(height: 16),
              Text(
                'Route non trouvée',
                style: TextStyle(color: AppColors.text, fontSize: 18),
              ),
              const SizedBox(height: 8),
              Text(
                state.matchedLocation,
                style: TextStyle(color: AppColors.textMuted, fontSize: 14),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go('/browse'),
                child: const Text('Aller à l\'accueil'),
              ),
            ],
          ),
        ),
      ),
    );

    return MaterialApp.router(
      title: 'FilebrowserApp',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      routerConfig: router,
    );
  }
}
