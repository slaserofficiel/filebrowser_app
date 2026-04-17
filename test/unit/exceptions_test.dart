import 'package:flutter_test/flutter_test.dart';
import 'package:filebrowser_app/core/errors/exceptions.dart';

void main() {
  group('AuthException', () {
    test('toString retourne le message', () {
      final exc = AuthException('Token expiré');
      expect(exc.toString(), 'AuthException: Token expiré');
    });

    test('message est accessible', () {
      final exc = AuthException('Accès refusé');
      expect(exc.message, 'Accès refusé');
    });
  });

  group('ApiException', () {
    test('toString retourne code et message', () {
      final exc = ApiException(403, 'Forbidden');
      expect(exc.toString(), 'ApiException(403): Forbidden');
    });

    test('statusCode et message sont accessibles', () {
      final exc = ApiException(404, 'Not found');
      expect(exc.statusCode, 404);
      expect(exc.message, 'Not found');
    });

    test('code 500 serveur interne', () {
      final exc = ApiException(500, 'Internal server error');
      expect(exc.toString(), contains('500'));
      expect(exc.toString(), contains('Internal server error'));
    });
  });

  group('NetworkException', () {
    test('toString retourne le message', () {
      final exc = NetworkException('Connexion refusée');
      expect(exc.toString(), 'NetworkException: Connexion refusée');
    });

    test('message est accessible', () {
      final exc = NetworkException('Timeout');
      expect(exc.message, 'Timeout');
    });
  });
}