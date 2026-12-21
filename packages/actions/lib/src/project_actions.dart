import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';
import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';
import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import 'action_exception.dart';
import 'journal_block_lookup.dart';
import 'links_block_lookup.dart';
import 'milestones_block_lookup.dart';
import 'project_details.dart';
import 'project_lookup.dart';
import 'tasks_block_lookup.dart';

/// Lecture et modification des projets à travers l'API.
///
/// Un projet se désigne par son id ou par son nom.
class ProjectActions {
  const ProjectActions({required this.apiClient, required this.registry});

  final ApiClient apiClient;
  final BlockRegistry registry;

  Future<List<ProjectSummary>> listProjects() async {
    final summaries = <ProjectSummary>[];
    for (final project in await apiClient.listProjects()) {
      final blocks = await apiClient.listBlocks(project.id);
      final progress = computeProjectProgress(blocks, registry);
      summaries.add(ProjectSummary(project: project, progress: progress));
    }
    return summaries;
  }

  Future<ProjectDetails> getProject(String projectReference) async {
    final project = await findProject(apiClient, projectReference);
    final blocks = await apiClient.listBlocks(project.id);
    final progress = computeProjectProgress(blocks, registry);

    return ProjectDetails(
      project: project,
      progress: progress,
      tasks: _readTasks(blocks),
      milestones: _readMilestones(blocks),
      journal: _readJournal(blocks),
      links: _readLinks(blocks),
    );
  }

  List<Task> _readTasks(List<Block> blocks) {
    final tasksBlock = findTasksBlock(blocks);
    if (tasksBlock == null) {
      return [];
    }
    return TaskList.fromData(tasksBlock.data).tasks;
  }

  List<Milestone> _readMilestones(List<Block> blocks) {
    final milestonesBlock = findMilestonesBlock(blocks);
    if (milestonesBlock == null) {
      return [];
    }
    return MilestoneList.fromData(milestonesBlock.data).milestones;
  }

  List<JournalEntry> _readJournal(List<Block> blocks) {
    final journalBlock = findJournalBlock(blocks);
    if (journalBlock == null) {
      return [];
    }
    return Journal.fromData(journalBlock.data).newestFirst;
  }

  List<Link> _readLinks(List<Block> blocks) {
    final linksBlock = findLinksBlock(blocks);
    if (linksBlock == null) {
      return [];
    }
    return LinkList.fromData(linksBlock.data).links;
  }

  Future<Project> createProject(String name) async {
    return apiClient.createProject(name);
  }

  /// Ajoute une tâche, en créant le bloc tâches si le projet n'en a pas.
  Future<TaskChange> addTask(
    String projectReference,
    String title, {
    DueDate? due,
  }) async {
    final project = await findProject(apiClient, projectReference);
    final tasksBlock = await _findOrAddTasksBlock(project);

    final updatedList = TaskList.fromData(tasksBlock.data)
        .withNewTask(title, due: due);
    await apiClient.updateBlockData(tasksBlock.id, updatedList.toData());
    return TaskChange(project: project, task: updatedList.tasks.last);
  }

  /// Marque la tâche [taskId] comme faite ou à faire.
  Future<TaskChange> setTaskDone(
    String projectReference,
    String taskId, {
    required bool done,
  }) async {
    TaskList change(TaskList taskList) {
      return taskList.withTaskDone(taskId, done: done);
    }

    return _changeTask(projectReference, taskId, change);
  }

  /// Donne à la tâche [taskId] l'échéance [due], ou l'enlève si `null`.
  Future<TaskChange> setTaskDue(
    String projectReference,
    String taskId,
    DueDate? due,
  ) async {
    TaskList change(TaskList taskList) {
      return taskList.withTaskDue(taskId, due);
    }

    return _changeTask(projectReference, taskId, change);
  }

  Future<TaskChange> _changeTask(
    String projectReference,
    String taskId,
    TaskList Function(TaskList taskList) change,
  ) async {
    final project = await findProject(apiClient, projectReference);
    final blocks = await apiClient.listBlocks(project.id);
    final tasksBlock = requireTasksBlock(blocks, project);

    final taskList = TaskList.fromData(tasksBlock.data);
    if (taskList.findTask(taskId) == null) {
      throw ActionException('Aucune tâche $taskId dans ${project.name}.');
    }

    final updatedList = change(taskList);
    await apiClient.updateBlockData(tasksBlock.id, updatedList.toData());
    return TaskChange(project: project, task: updatedList.findTask(taskId)!);
  }

  Future<Block> _findOrAddTasksBlock(Project project) async {
    final blocks = await apiClient.listBlocks(project.id);
    final existingBlock = findTasksBlock(blocks);
    if (existingBlock != null) {
      return existingBlock;
    }
    return apiClient.addBlock(project.id, const TasksBlockType().id);
  }
}
