/// Résultat d'une fusion : la version à garder, et si elle diffère de celle déjà stockée.
class Merge<T> {
  const Merge(this.value, {required this.changed});

  final T value;
  final bool changed;
}

/// La plus récente des deux dates.
DateTime latestOf(DateTime first, DateTime second) {
  if (second.isAfter(first)) {
    return second;
  }
  return first;
}
