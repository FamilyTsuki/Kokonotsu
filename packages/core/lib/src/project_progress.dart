import 'block.dart';
import 'block_registry.dart';

/// Moyenne de l'avancement des blocs, ou `null` si aucun n'en mesure.
double? computeProjectProgress(List<Block> blocks, BlockRegistry registry) {
  var progressSum = 0.0;
  var measuredBlockCount = 0;

  for (final block in blocks) {
    final progress = _blockProgress(block, registry);
    if (progress == null) {
      continue;
    }
    progressSum += progress;
    measuredBlockCount += 1;
  }

  if (measuredBlockCount == 0) {
    return null;
  }
  return progressSum / measuredBlockCount;
}

double? _blockProgress(Block block, BlockRegistry registry) {
  if (block.isDeleted) {
    return null;
  }
  final type = registry.find(block.type);
  if (type == null) {
    return null;
  }
  return type.computeProgress(block.data);
}
