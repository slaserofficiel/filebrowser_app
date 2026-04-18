import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/filebrowser_api.dart';
import '../../data/repositories/file_repository_impl.dart';
import '../../domain/repositories/file_repository.dart';
import '../../core/utils/debug_log_service.dart';
import '../../core/utils/biometric_service.dart';

final apiProvider = Provider<FilebrowserApi>((ref) {
  final api = FilebrowserApi();
  api.onUnauthorized = () {
    ref.read(authProvider.notifier).logout();
  };
  return api;
});

final fileRepositoryProvider = Provider<FileRepository>((ref) {
  final api = ref.watch(apiProvider);
  return FileRepositoryImpl(api);
});

final biometricServiceProvider = Provider<BiometricService>((ref) => BiometricService());

enum AuthStatus { unknown, authenticated, unauthenticated, locked }

class AuthNotifier extends AsyncNotifier<AuthStatus> {
  @override
  Future<AuthStatus> build() async {
    DebugLogService.instance.debug('authProvider.build()', source: 'Auth');
    final api = ref.read(apiProvider);
    final loggedIn = await api.isLoggedIn();

    if (loggedIn) {
      return AuthStatus.locked;
    }

    return AuthStatus.unauthenticated;
  }

  Future<void> unlock() async {
    final bio = ref.read(biometricServiceProvider);
    final available = await bio.isBiometricAvailable();

    if (!available) {
      state = const AsyncData(AuthStatus.authenticated);
      return;
    }

    final success = await bio.authenticate();
    if (success) {
      state = const AsyncData(AuthStatus.authenticated);
    }
  }

  Future<void> login(String serverUrl, String username, String password) async {
    DebugLogService.instance.info('authNotifier.login($username @ $serverUrl)', source: 'Auth');
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(apiProvider).login(serverUrl, username, password);
      DebugLogService.instance.info('authNotifier.login() → SUCCESS', source: 'Auth');
      return AuthStatus.authenticated;
    });
    if (state.hasError) {
      DebugLogService.instance.error('authNotifier.login() → FAIL: ${state.error}', source: 'Auth');
    }
  }

  Future<void> logout() async {
    DebugLogService.instance.info('authNotifier.logout()', source: 'Auth');
    await ref.read(apiProvider).logout();
    state = const AsyncData(AuthStatus.unauthenticated);
    DebugLogService.instance.info('authNotifier.logout() → done', source: 'Auth');
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, AuthStatus>(AuthNotifier.new);
