const _defaultScheme = 'https';
const _schemeSeparator = '://';

/// Adresse tapée par l'utilisateur, avec `https://` si elle n'a pas de
/// schéma. Lance une [FormatException] si elle n'est pas utilisable.
String normalizeLinkAddress(String text) {
  var address = text.trim();
  if (address.isEmpty) {
    throw const FormatException('The address is empty.');
  }
  if (!address.contains(_schemeSeparator)) {
    address = '$_defaultScheme$_schemeSeparator$address';
  }
  final uri = Uri.tryParse(address);
  if (uri == null || uri.host.isEmpty) {
    throw FormatException('"$text" is not a valid address.');
  }
  return address;
}
