import 'block_type.dart';

/// Types de blocs disponibles, indexés par identifiant.
class BlockRegistry {
  final Map<String, BlockType> _typesById = {};

  void register(BlockType type) {
    if (_typesById.containsKey(type.id)) {
      throw StateError('Block type "${type.id}" is already registered.');
    }
    _typesById[type.id] = type;
  }

  BlockType? find(String typeId) {
    return _typesById[typeId];
  }

  List<BlockType> get types {
    return List.unmodifiable(_typesById.values);
  }
}
