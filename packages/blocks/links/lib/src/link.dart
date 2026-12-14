const _idKey = 'id';
const _titleKey = 'title';
const _urlKey = 'url';

/// Un lien utile du projet : un titre et une adresse.
class Link {
  const Link({required this.id, required this.title, required this.url});

  factory Link.fromData(Object? data, int index) {
    if (data is! Map) {
      throw FormatException('Link $index must be an object.');
    }
    return Link(
      id: _readString(data, _idKey, index),
      title: _readString(data, _titleKey, index),
      url: _readString(data, _urlKey, index),
    );
  }

  static String _readString(Map<Object?, Object?> data, String key, int index) {
    final value = data[key];
    if (value is! String) {
      throw FormatException('Link $index: field "$key" must be a string.');
    }
    return value;
  }

  final String id;
  final String title;
  final String url;

  Link withContent({required String title, required String url}) {
    return Link(id: id, title: title, url: url);
  }

  Map<String, Object?> toData() {
    return {_idKey: id, _titleKey: title, _urlKey: url};
  }
}
