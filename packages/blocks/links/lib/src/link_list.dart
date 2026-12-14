import 'link.dart';

const _linksKey = 'links';

/// Les liens d'un bloc liens, dans l'ordre où ils ont été ajoutés.
class LinkList {
  const LinkList(this.links);

  factory LinkList.fromData(Map<String, Object?> data) {
    final rawLinks = data[_linksKey];
    if (rawLinks is! List) {
      throw const FormatException('Field "$_linksKey" must be a list.');
    }

    final links = <Link>[];
    for (var index = 0; index < rawLinks.length; index++) {
      links.add(Link.fromData(rawLinks[index], index));
    }
    return LinkList(links);
  }

  final List<Link> links;

  /// Le lien [linkId], ou `null` s'il n'existe pas.
  Link? findLink(String linkId) {
    for (final link in links) {
      if (link.id == linkId) {
        return link;
      }
    }
    return null;
  }

  /// Nouvelle liste avec un lien ajouté à la fin.
  LinkList withNewLink({required String title, required String url}) {
    final newLink = Link(
      id: '${_highestNumericId() + 1}',
      title: title,
      url: url,
    );
    return LinkList([...links, newLink]);
  }

  /// Nouvelle liste où le lien [linkId] a un nouveau titre et une nouvelle
  /// adresse.
  LinkList withLinkChanged(
    String linkId, {
    required String title,
    required String url,
  }) {
    final updatedLinks = <Link>[];
    for (final link in links) {
      if (link.id == linkId) {
        updatedLinks.add(link.withContent(title: title, url: url));
      } else {
        updatedLinks.add(link);
      }
    }
    return LinkList(updatedLinks);
  }

  /// Nouvelle liste sans le lien [linkId].
  LinkList withoutLink(String linkId) {
    final remainingLinks = <Link>[];
    for (final link in links) {
      if (link.id != linkId) {
        remainingLinks.add(link);
      }
    }
    return LinkList(remainingLinks);
  }

  int _highestNumericId() {
    var highestId = 0;
    for (final link in links) {
      final numericId = int.tryParse(link.id);
      if (numericId != null && numericId > highestId) {
        highestId = numericId;
      }
    }
    return highestId;
  }

  Map<String, Object?> toData() {
    final rawLinks = <Map<String, Object?>>[];
    for (final link in links) {
      rawLinks.add(link.toData());
    }
    return {_linksKey: rawLinks};
  }
}
