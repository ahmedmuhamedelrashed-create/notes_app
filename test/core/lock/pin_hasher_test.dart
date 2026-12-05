import 'package:notes_app/core/lock/pin_hasher.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const hasher = PinHasher();

  group('PinHasher', () {
    test('verifies the PIN it hashed', () {
      final salt = hasher.generateSalt();
      final hash = hasher.hash('1234', salt);

      expect(hasher.verify(pin: '1234', salt: salt, expectedHash: hash), isTrue);
    });

    test('rejects a different PIN', () {
      final salt = hasher.generateSalt();
      final hash = hasher.hash('1234', salt);

      expect(hasher.verify(pin: '1235', salt: salt, expectedHash: hash), isFalse);
    });

    test('the same PIN with another salt produces another hash', () {
      final first = hasher.hash('1234', hasher.generateSalt());
      final second = hasher.hash('1234', hasher.generateSalt());

      expect(first, isNot(equals(second)));
    });

    test('never stores the PIN itself', () {
      final salt = hasher.generateSalt();
      final hash = hasher.hash('987654', salt);

      expect(hash, isNot(contains('987654')));
      expect(hash.length, 64);
    });
  });
}
