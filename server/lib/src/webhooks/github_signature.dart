import 'dart:convert';

import 'package:cryptography/cryptography.dart';

import '../auth/constant_time.dart';
import '../auth/hex.dart';

const githubSignatureHeader = 'x-hub-signature-256';
const _signaturePrefix = 'sha256=';

/// Vrai si [signature] est la signature HMAC-SHA256 de [body] avec [secret],
/// au format de l'en-tête `X-Hub-Signature-256` de GitHub.
Future<bool> hasValidGithubSignature({
  required List<int> body,
  required String? signature,
  required String secret,
}) async {
  if (signature == null) {
    return false;
  }
  final mac = await Hmac.sha256().calculateMac(
    body,
    secretKey: SecretKey(utf8.encode(secret)),
  );
  final expectedSignature = '$_signaturePrefix${toHex(mac.bytes)}';
  return constantTimeEquals(
    utf8.encode(signature),
    utf8.encode(expectedSignature),
  );
}
