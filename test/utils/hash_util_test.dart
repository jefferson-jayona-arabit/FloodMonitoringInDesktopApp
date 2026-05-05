import 'package:flutter_test/flutter_test.dart';
import 'package:flood_monitoring/utils/hash_util.dart';

void main() {
  group('HashPassword', () {
    late HashPassword hashPassword;

    setUp(() {
      hashPassword = HashPassword();
    });

    test('hashPassword should return a non-empty string', () {
      const password = 'testPassword123';
      final hashed = hashPassword.hashPassword(password);

      expect(hashed, isNotEmpty);
      expect(hashed, isNot(equals(password)));
    });

    test('hashPassword should produce different hashes for different passwords', () {
      const password1 = 'password1';
      const password2 = 'password2';

      final hash1 = hashPassword.hashPassword(password1);
      final hash2 = hashPassword.hashPassword(password2);

      expect(hash1, isNot(equals(hash2)));
    });

    test('hashPassword should include salt in the hash', () {
      const password = 'testPassword';
      final hashed = hashPassword.hashPassword(password);

      expect(hashed, startsWith(r'$2'));
    });

    test('validPassword should return true for correct password', () {
      const password = 'correctPassword';
      final hashed = hashPassword.hashPassword(password);

      final isValid = hashPassword.validPassword(password, hashed);
      expect(isValid, isTrue);
    });

    test('validPassword should return false for incorrect password', () {
      const correctPassword = 'correctPassword';
      const wrongPassword = 'wrongPassword';

      final hashed = hashPassword.hashPassword(correctPassword);

      final isValid = hashPassword.validPassword(wrongPassword, hashed);
      expect(isValid, isFalse);
    });

    test('validPassword should return false for empty password', () {
      const password = 'testPassword';
      const emptyPassword = '';

      final hashed = hashPassword.hashPassword(password);

      final isValid = hashPassword.validPassword(emptyPassword, hashed);
      expect(isValid, isFalse);
    });

    test('validPassword should throw exception for invalid hash', () {
      const password = 'testPassword';
      const invalidHash = 'invalid-hash';

      expect(() => hashPassword.validPassword(password, invalidHash), throwsA(isA<ArgumentError>()));
    });

    test('multiple instances should produce different hashes for same password', () {
      const password = 'samePassword';

      final hashPassword1 = HashPassword();
      final hashPassword2 = HashPassword();

      final hash1 = hashPassword1.hashPassword(password);
      final hash2 = hashPassword2.hashPassword(password);

      expect(hash1, isNot(equals(hash2)));
    });

    test('hashPassword should handle special characters', () {
      const password = 'P@ssw0rd!@#\$%^&*()';
      final hashed = hashPassword.hashPassword(password);

      expect(hashed, isNotEmpty);
      expect(hashed, isNot(equals(password)));

      final isValid = hashPassword.validPassword(password, hashed);
      expect(isValid, isTrue);
    });

    test('hashPassword should handle unicode characters', () {
      const password = '密码123';
      final hashed = hashPassword.hashPassword(password);

      expect(hashed, isNotEmpty);
      expect(hashed, isNot(equals(password)));

      final isValid = hashPassword.validPassword(password, hashed);
      expect(isValid, isTrue);
    });
  });
}