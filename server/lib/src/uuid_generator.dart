import 'dart:math';

const _byteCount = 16;
const _byteRange = 256;
const _versionByteIndex = 6;
const _variantByteIndex = 8;
const _versionMask = 0x0f;
const _versionFour = 0x40;
const _variantMask = 0x3f;
const _variantRfc4122 = 0x80;
const _hexRadix = 16;
const _hexDigitsPerByte = 2;
const _dashPositions = {4, 6, 8, 10};

final _random = Random.secure();

/// Génère un identifiant UUID version 4.
String generateUuidV4() {
  final bytes = _randomBytes();
  bytes[_versionByteIndex] =
      (bytes[_versionByteIndex] & _versionMask) | _versionFour;
  bytes[_variantByteIndex] =
      (bytes[_variantByteIndex] & _variantMask) | _variantRfc4122;
  return _formatAsUuid(bytes);
}

List<int> _randomBytes() {
  final bytes = <int>[];
  for (var index = 0; index < _byteCount; index++) {
    bytes.add(_random.nextInt(_byteRange));
  }
  return bytes;
}

String _formatAsUuid(List<int> bytes) {
  final buffer = StringBuffer();
  for (var index = 0; index < bytes.length; index++) {
    if (_dashPositions.contains(index)) {
      buffer.write('-');
    }
    buffer.write(
      bytes[index].toRadixString(_hexRadix).padLeft(_hexDigitsPerByte, '0'),
    );
  }
  return buffer.toString();
}
