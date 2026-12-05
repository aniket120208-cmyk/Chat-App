import 'package:chat_app1/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('name', () {
    test('rejects empty and too short values', () {
      expect(Validators.name(null), 'Name is required');
      expect(Validators.name('   '), 'Name is required');
      expect(Validators.name('A'), 'Name must be at least 2 characters');
    });

    test('rejects values over 100 characters', () {
      expect(
        Validators.name('a' * 101),
        'Name must be at most 100 characters',
      );
    });

    test('accepts a valid name', () {
      expect(Validators.name('Asha'), isNull);
    });
  });

  group('mobile', () {
    test('rejects empty and malformed numbers', () {
      expect(Validators.mobile(''), 'Mobile number is required');
      expect(Validators.mobile('12345'), 'Enter a valid mobile number');
      expect(Validators.mobile('98765abcde'), 'Enter a valid mobile number');
    });

    test('accepts valid numbers', () {
      expect(Validators.mobile('9876543210'), isNull);
      expect(Validators.mobile('+919876543210'), isNull);
    });
  });

  group('email', () {
    test('rejects empty and malformed emails', () {
      expect(Validators.email(''), 'Email is required');
      expect(Validators.email('plainaddress'), 'Enter a valid email address');
      expect(Validators.email('a@b'), 'Enter a valid email address');
    });

    test('accepts a valid email', () {
      expect(Validators.email('asha@example.com'), isNull);
    });
  });

  group('password', () {
    test('enforces length, letter and number', () {
      expect(Validators.password(''), 'Password is required');
      expect(
        Validators.password('abc123'),
        'Password must be at least 8 characters',
      );
      expect(
        Validators.password('12345678'),
        'Password must contain a letter',
      );
      expect(
        Validators.password('abcdefgh'),
        'Password must contain a number',
      );
    });

    test('accepts a valid password', () {
      expect(Validators.password('abc12345'), isNull);
    });

    test('login password only requires a value', () {
      expect(Validators.loginPassword(''), 'Password is required');
      expect(Validators.loginPassword('x'), isNull);
    });
  });

  group('message', () {
    test('rejects blank text', () {
      expect(Validators.message(null), 'Message cannot be empty');
      expect(Validators.message('   '), 'Message cannot be empty');
    });

    test('accepts text', () {
      expect(Validators.message('hello'), isNull);
    });
  });
}