import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

const _secretLength = 32;
const _secretPrefix = 'koko_';
const _hexRadix = 16;
const _hexDigitsPerByte = 2;

/// Nouveau secret de token, à ne montrer qu'une seule fois.
String generateTokenSecret() {
  final bytes = secureRandomBytes(_secretLength);
  final encoded = base64Url.encode(bytes).replaceAll('=', '');
  return '$_secretPrefix$encoded';
}

/// Hash SHA-256 d'un secret, en hexadécimal.
Future<String> hashTokenSecret(String secret) async {
  final hash = await Sha256().hash(utf8.encode(secret));
  final buffer = StringBuffer();
  for (final byte in hash.bytes) {
    buffer.write(byte.toRadixString(_hexRadix).padLeft(_hexDigitsPerByte, '0'));
  }
  return buffer.toString();
}
