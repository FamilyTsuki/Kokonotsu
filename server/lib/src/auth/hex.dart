const _hexRadix = 16;
const _hexDigitsPerByte = 2;

/// [bytes] en hexadécimal minuscule, deux chiffres par octet.
String toHex(List<int> bytes) {
  final buffer = StringBuffer();
  for (final byte in bytes) {
    buffer.write(byte.toRadixString(_hexRadix).padLeft(_hexDigitsPerByte, '0'));
  }
  return buffer.toString();
}
