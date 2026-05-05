import 'package:flutter_test/flutter_test.dart';
import 'package:flood_monitoring/utils/encrypt_util.dart';

void main() {
  group('Encryption', () {
    const plainText = 'Hello World';
    late String encryptedText;

    setUp(() {
      encryptedText = Encryption.encryptText(plainText);
    });

    test('encryptText should return a non-empty string', () {
      expect(encryptedText, isNotEmpty);
      expect(encryptedText, isNot(equals(plainText)));
    });

    test('encryptText should return base64 encoded string', () {
      expect(encryptedText, matches(r'^[A-Za-z0-9+/]*={0,2}$'));
    });

    test('encryptText should produce different output for different inputs', () {
      const differentText = 'Different Text';
      final differentEncrypted = Encryption.encryptText(differentText);

      expect(differentEncrypted, isNot(equals(encryptedText)));
    });

    test('encryptText should be deterministic for same input', () {
      final encryptedAgain = Encryption.encryptText(plainText);
      expect(encryptedAgain, equals(encryptedText));
    });

    test('decryptText should correctly decrypt encrypted text', () {
      final decryptedText = Encryption.decryptText(encryptedText);
      expect(decryptedText, equals(plainText));
    });

    test('decryptText should handle empty string', () {
      expect(() => Encryption.decryptText(''), throwsA(isA<RangeError>()));
    });

    test('decryptText should handle invalid base64', () {
      expect(() => Encryption.decryptText('invalid-base64!'), throwsA(isA<Exception>()));
    });

    test('round trip encryption/decryption should work', () {
      const testCases = [
        'Simple text',
        'Text with numbers 123',
        'Text with special chars !@#\$%^&*()',
        'Unicode: 你好世界 🌍',
      ];

      for (final testCase in testCases) {
        final encrypted = Encryption.encryptText(testCase);
        final decrypted = Encryption.decryptText(encrypted);
        expect(decrypted, equals(testCase));
      }
    });
  });
}