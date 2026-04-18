import 'package:local_auth/local_auth.dart';
import 'package:flutter/services.dart';
import 'debug_log_service.dart';

class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> isBiometricAvailable() async {
    try {
      final bool canAuthenticateWithBiometrics = await _auth.canCheckBiometrics;
      final bool canAuthenticate = canAuthenticateWithBiometrics || await _auth.isDeviceSupported();
      return canAuthenticate;
    } on PlatformException catch (e) {
      DebugLogService.instance.error('Error checking biometrics: $e', source: 'Biometric');
      return false;
    }
  }

  Future<bool> authenticate() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Veuillez vous authentifier pour accéder à vos fichiers',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false, // Permet aussi le PIN/Schéma si la biométrie échoue
        ),
      );
    } on PlatformException catch (e) {
      DebugLogService.instance.error('Error during biometric auth: $e', source: 'Biometric');
      return false;
    }
  }
}
