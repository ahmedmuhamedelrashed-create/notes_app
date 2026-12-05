import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Salted SHA-256 verifier for the app PIN.
///
/// This protects against someone reading the database file and seeing the PIN
/// in plain text. It is not a substitute for the OS keychain, which is the next
/// step if the PIN ever protects exported data.
class PinHasher {
  const PinHasher();

  String generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String hash(String pin, String salt) {
    return sha256.convert(utf8.encode('$salt:$pin')).toString();
  }

  bool verify({required String pin, required String salt, required String expectedHash}) {
    return hash(pin, salt) == expectedHash;
  }
}
