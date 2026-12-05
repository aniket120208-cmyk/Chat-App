import 'package:chat_app1/core/errors/error_mapper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('auth errors', () {
    test('maps wrong credentials to one friendly message', () {
      for (final code in [
        'user-not-found',
        'wrong-password',
        'invalid-credential',
      ]) {
        expect(
          ErrorMapper.auth(FirebaseAuthException(code: code)).message,
          'Incorrect email or password',
        );
      }
    });

    test('maps an existing email', () {
      expect(
        ErrorMapper.auth(FirebaseAuthException(code: 'email-already-in-use'))
            .message,
        'An account already exists for this email',
      );
    });

    test('maps a network failure', () {
      expect(
        ErrorMapper.auth(
          FirebaseAuthException(code: 'network-request-failed'),
        ).message,
        'No internet connection',
      );
    });

    test('falls back for unknown codes', () {
      expect(
        ErrorMapper.auth(FirebaseAuthException(code: 'something-new')).message,
        'Authentication failed. Please try again',
      );
    });
  });

  group('firestore errors', () {
    test('maps permission denied', () {
      expect(
        ErrorMapper.firestore(
          FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
        ).message,
        'You do not have permission to do that',
      );
    });

    test('maps unavailable to a network message', () {
      expect(
        ErrorMapper.firestore(
          FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
        ).message,
        'Network error. Check your connection',
      );
    });

    test('falls back for unknown codes', () {
      expect(
        ErrorMapper.firestore(
          FirebaseException(plugin: 'cloud_firestore', code: 'other'),
        ).message,
        'Something went wrong. Please try again',
      );
    });
  });
}