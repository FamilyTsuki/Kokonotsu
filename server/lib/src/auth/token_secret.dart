import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'hex.dart';

const _secretLength = 32;
const _secretPrefix = 'koko_';

/// Nouveau secret de token, à ne montrer qu'une seule fois.
String generateTokenSecret() {
  final bytes = secureRandomBytes(_secretLength);
  final encoded = base64Url.encode(bytes).replaceAll('=', '');
  return '$_secretPrefix$encoded';
}

/// Hash SHA-256 d'un secret, en hexadécimal.
Future<String> hashTokenSecret(String secret) async {
  final hash = await Sha256().hash(utf8.encode(secret));
  return toHex(hash.bytes);
}
