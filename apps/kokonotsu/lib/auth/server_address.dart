const _defaultScheme = 'https';
const _allowedSchemes = {'http', 'https'};

/// Adresse du serveur tapée par l'utilisateur, avec `https://` si elle n'a
/// pas de schéma. Lance une [FormatException] si elle n'est pas utilisable.
Uri parseServerAddress(String text) {
  var address = text.trim();
  while (address.endsWith('/')) {
    address = address.substring(0, address.length - 1);
  }
  if (address.isEmpty) {
    throw const FormatException('Indique l\'adresse du serveur.');
  }
  if (!address.contains('://')) {
    address = '$_defaultScheme://$address';
  }

  final uri = Uri.tryParse(address);
  if (uri == null || uri.host.isEmpty) {
    throw FormatException('« $text » n\'est pas une adresse valide.');
  }
  if (!_allowedSchemes.contains(uri.scheme)) {
    throw const FormatException(
      'L\'adresse doit commencer par http:// ou https://.',
    );
  }
  return uri;
}
