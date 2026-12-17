/// Éléments changés après un numéro de changement, et le numéro du dernier.
class Changes<T> {
  const Changes(this.items, this.lastChangeNumber);

  final List<T> items;

  /// Numéro du dernier changement listé, ou celui demandé s'il n'y en a aucun.
  final int lastChangeNumber;
}

/// Numéros de changement croissants, partagés par les projets et les blocs.
class ChangeCounter {
  var _lastNumber = 0;

  int next() {
    _lastNumber += 1;
    return _lastNumber;
  }
}
