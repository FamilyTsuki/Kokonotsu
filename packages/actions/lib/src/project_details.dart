import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';
import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';
import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

/// Un projet et son avancement.
class ProjectSummary {
  const ProjectSummary({required this.project, required this.progress});

  final Project project;
  final double? progress;
}

/// Un projet, son avancement et ses blocs. Le contenu de chaque bloc se lit
/// avec la fonction de son type, comme [readTasks].
class ProjectDetails {
  const ProjectDetails({
    required this.project,
    required this.progress,
    required this.blocks,
  });

  final Project project;
  final double? progress;
  final List<Block> blocks;
}

/// Une tâche qui vient d'être ajoutée ou modifiée.
class TaskChange {
  const TaskChange({required this.project, required this.task});

  final Project project;
  final Task task;
}

/// Une étape qui vient d'être ajoutée ou modifiée.
class MilestoneChange {
  const MilestoneChange({required this.project, required this.milestone});

  final Project project;
  final Milestone milestone;
}

/// Une note qui vient d'être écrite dans le journal.
class JournalEntryChange {
  const JournalEntryChange({required this.project, required this.entry});

  final Project project;
  final JournalEntry entry;
}

/// Un lien qui vient d'être ajouté ou supprimé.
class LinkChange {
  const LinkChange({required this.project, required this.link});

  final Project project;
  final Link link;
}
