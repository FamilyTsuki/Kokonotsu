import 'changes.dart';

/// Numéro du dernier changement de chaque élément, pour les stockages en mémoire.
class InMemoryChanges {
  InMemoryChanges(this._counter);

  final ChangeCounter _counter;
  final Map<String, int> _changeNumbersById = {};

  void recordChange(String id) {
    _changeNumbersById[id] = _counter.next();
  }

  /// Ids changés après [changeNumber], du plus ancien au plus récent changement.
  List<String> idsChangedSince(int changeNumber) {
    final changedIds = <String>[];
    for (final entry in _changeNumbersById.entries) {
      if (entry.value > changeNumber) {
        changedIds.add(entry.key);
      }
    }
    changedIds.sort(_compareByChangeNumber);
    return changedIds;
  }

  /// Plus grand numéro de changement après [changeNumber], ou [changeNumber].
  int lastNumberSince(int changeNumber) {
    var lastNumber = changeNumber;
    for (final number in _changeNumbersById.values) {
      if (number > lastNumber) {
        lastNumber = number;
      }
    }
    return lastNumber;
  }

  int _compareByChangeNumber(String firstId, String secondId) {
    final firstNumber = _changeNumbersById[firstId]!;
    final secondNumber = _changeNumbersById[secondId]!;
    return firstNumber.compareTo(secondNumber);
  }
}
