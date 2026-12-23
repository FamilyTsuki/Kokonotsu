import 'dart:convert';

import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import 'action_exception.dart';
import 'milestones_block_lookup.dart';
import 'project_actions.dart';
import 'project_description_check.dart';
import 'tasks_block_lookup.dart';

typedef PlannedNote = ({String text, NoteKind kind});

class ProjectPlan {
  const ProjectPlan({
    required this.name,
    required this.tasks,
    required this.milestones,
    required this.notes,
    this.description = '',
  });

  final String name;

  /// Description du projet, vide s'il n'y en a pas.
  final String description;
  final TaskList tasks;
  final MilestoneList milestones;
  final List<PlannedNote> notes;

  bool matchesBlocks(List<Block> blocks) {
    final storedTasks = TaskList(readTasks(blocks));
    final storedMilestones = MilestoneList(readMilestones(blocks));
    return jsonEncode(storedTasks.toData()) == jsonEncode(tasks.toData()) &&
        jsonEncode(storedMilestones.toData()) ==
            jsonEncode(milestones.toData());
  }

  List<Block> buildBlocks(Project project, BlockRegistry registry) {
    final blocks = <Block>[];
    void add(BlockType type, Map<String, Object?> data) {
      final registered = registry.find(type.id);
      if (registered == null) {
        throw ActionException('Bloc indisponible : ${type.id}.');
      }
      final error = registered.findDataError(data);
      if (error != null) {
        throw ActionException(error);
      }
      blocks.add(
        Block(
          id: generateUuidV4(),
          projectId: project.id,
          type: registered.id,
          position: blocks.length,
          schemaVersion: registered.schemaVersion,
          data: data,
          updatedAt: project.createdAt,
        ),
      );
    }

    if (tasks.tasks.isNotEmpty) {
      add(const TasksBlockType(), tasks.toData());
    }
    if (milestones.milestones.isNotEmpty) {
      add(const MilestonesBlockType(), milestones.toData());
    }
    return blocks;
  }
}

extension ProjectPlanActions on ProjectActions {
  Future<void> _checkProjectName(String name) async {
    for (final existing in await apiClient.listProjects()) {
      if (existing.name.trim().toLowerCase() == name.toLowerCase()) {
        throw ActionException(
          'Le projet « ${existing.name} » existe déjà. Vérifier ${existing.id} avant de continuer.',
        );
      }
    }
  }

  Future<String> createProjectPlan(ProjectPlan plan) async {
    final now = DateTime.now().toUtc();
    final project = Project(
      id: generateUuidV4(),
      name: plan.name,
      createdAt: now,
      updatedAt: now,
    ).withDescription(checkProjectDescription(plan.description), now);
    final blocks = plan.buildBlocks(project, registry);
    final notes = [
      for (final item in plan.notes)
        Note.create(
          text: item.text,
          kind: item.kind,
          projectId: project.id,
          now: now,
        ),
    ];
    await _checkProjectName(plan.name);
    if (notes.isNotEmpty) {
      await _checkNotesSupport(project.id);
    }
    final saved = await apiClient.syncNewProject(project, blocks, notes);
    final found = saved.projects.any(
      (p) => p.id == project.id && p.name == project.name && !p.isDeleted,
    );
    final storedBlocks = {
      for (final b in saved.blocks)
        if (b.projectId == project.id && !b.isDeleted) b.id: b,
    };
    final storedNotes = {
      for (final n in saved.notes)
        if (n.projectId.value == project.id && !n.isDeleted) n.id: n,
    };
    final complete =
        found &&
        blocks.every((b) => storedBlocks[b.id]?.type == b.type) &&
        plan.matchesBlocks(storedBlocks.values.toList()) &&
        notes.every(
          (n) =>
              storedNotes[n.id]?.text.value == n.text.value &&
              storedNotes[n.id]?.kind.value == n.kind.value &&
              storedNotes[n.id]?.status.value == NoteStatus.filed,
        );
    if (!complete) {
      throw ActionException(
        'Création non vérifiée. Contrôler le projet ${project.id} avant toute nouvelle tentative.',
      );
    }
    return project.id;
  }

  Future<void> _checkNotesSupport(String projectId) async {
    try {
      await apiClient.listNotes(projectId: projectId);
    } on ApiException catch (error) {
      if (error.statusCode != 404) {
        rethrow;
      }
      throw const ActionException(
        'Le serveur ne prend pas en charge les notes. Projet non créé.',
      );
    }
  }
}
