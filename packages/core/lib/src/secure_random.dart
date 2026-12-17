import 'dart:math';

const _byteRange = 256;

final _random = Random.secure();

/// Octets aléatoires adaptés à un usage cryptographique.
List<int> secureRandomBytes(int count) {
  final bytes = <int>[];
  for (var index = 0; index < count; index++) {
    bytes.add(_random.nextInt(_byteRange));
  }
  return bytes;
}
