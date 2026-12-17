import 'package:cryptography/cryptography.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'constant_time.dart';

const _saltLength = 16;
const _argon2Parallelism = 1;
const _argon2MemoryInKibibytes = 19456;
const _argon2Iterations = 2;
const _argon2HashLength = 32;

/// Argon2id avec les paramètres recommandés par l'OWASP.
final recommendedPasswordAlgorithm = Argon2id(
  parallelism: _argon2Parallelism,
  memory: _argon2MemoryInKibibytes,
  iterations: _argon2Iterations,
  hashLength: _argon2HashLength,
);

/// Vérifie un mot de passe sans garder sa valeur en clair.
class PasswordCheck {
  PasswordCheck._(this._algorithm, this._salt, this._expectedHash);

  static Future<PasswordCheck> fromPassword(
    String password, {
    required KdfAlgorithm algorithm,
  }) async {
    final salt = secureRandomBytes(_saltLength);
    final expectedHash = await _hash(algorithm, password, salt);
    return PasswordCheck._(algorithm, salt, expectedHash);
  }

  final KdfAlgorithm _algorithm;
  final List<int> _salt;
  final List<int> _expectedHash;

  Future<bool> matches(String candidate) async {
    final candidateHash = await _hash(_algorithm, candidate, _salt);
    return constantTimeEquals(candidateHash, _expectedHash);
  }
}

Future<List<int>> _hash(
  KdfAlgorithm algorithm,
  String password,
  List<int> salt,
) async {
  final key = await algorithm.deriveKeyFromPassword(
    password: password,
    nonce: salt,
  );
  return key.extractBytes();
}
