import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';

import '../../commands/check_mark.dart';

/// Écrit les étapes dans [output], une par ligne avec sa case, son id et sa
/// date cible.
void writeMilestones(StringSink output, List<Milestone> milestones) {
  if (milestones.isEmpty) {
    return;
  }
  output.writeln('Étapes :');
  for (final milestone in milestones) {
    var line =
        '${checkMark(milestone.reached)} ${milestone.id}  ${milestone.title}';
    final target = milestone.target;
    if (target != null) {
      line = '$line  (prévue le ${target.toIso()})';
    }
    output.writeln(line);
  }
}
