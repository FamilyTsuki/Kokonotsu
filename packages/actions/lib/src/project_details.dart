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

/// Un projet, son avancement, ses tâches, ses étapes, son journal et ses
/// liens.
class ProjectDetails {
  const ProjectDetails({
    required this.project,
    required this.progress,
    required this.tasks,
    required this.milestones,
    required this.journal,
    required this.links,
  });

  final Project project;
  final double? progress;
  final List<Task> tasks;
  final List<Milestone> milestones;

  /// Notes du journal, de la plus récente à la plus ancienne.
  final List<JournalEntry> journal;

  /// Liens utiles, dans l'ordre où ils ont été ajoutés.
  final List<Link> links;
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
