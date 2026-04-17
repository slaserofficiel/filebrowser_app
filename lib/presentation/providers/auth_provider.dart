import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/filebrowser_api.dart';
import '../../core/utils/debug_log_service.dart';

final apiProvider = Provider<FilebrowserApi>((ref) => FilebrowserApi());

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthNotifier extends AsyncNotifier<AuthStatus> {
  @override
  Future<AuthStatus> build() async {
    DebugLogService.instance.debug('authProvider.build()', source: 'Auth');
    final api = ref.read(apiProvider);
    final loggedIn = await api.isLoggedIn();
    DebugLogService.instance.info(
      'authProvider.build() → ${loggedIn ? "authenticated" : "unauthenticated"}',
      source: 'Auth',
    );
    return loggedIn ? AuthStatus.authenticated : AuthStatus.unauthenticated;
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
