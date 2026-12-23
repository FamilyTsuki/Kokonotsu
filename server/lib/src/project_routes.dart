import 'dart:io';

import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'json_http.dart';
import 'project_repository.dart';

const _nameField = 'name';
const _descriptionField = 'description';

/// Routes de l'API pour les projets.
class ProjectRoutes {
  ProjectRoutes({
    required this.repository,
    required this.generateId,
    required this.now,
  });

  final ProjectRepository repository;
  final String Function() generateId;
  final DateTime Function() now;

  void register(Router router) {
    router.get('/projects', _listProjects);
    router.get('/projects/<id>', _getProject);
    router.post('/projects', _createProject);
    router.patch('/projects/<id>', _changeProject);
    router.delete('/projects/<id>', _deleteProject);
  }

  Future<Response> _listProjects(Request request) async {
    final projectsJson = <Map<String, Object?>>[];
    for (final project in await repository.listProjects()) {
      if (project.isDeleted) {
        continue;
      }
      projectsJson.add(project.toJson());
    }
    return jsonResponse(HttpStatus.ok, projectsJson);
  }

  Future<Response> _getProject(Request request, String id) async {
    final project = await _findActiveProject(id);
    if (project == null) {
      return _projectNotFound(id);
    }
    return jsonResponse(HttpStatus.ok, project.toJson());
  }

  Future<Response> _createProject(Request request) async {
    final reading = await _readChanges(request);
    final changes = reading.changes;
    if (changes == null) {
      return reading.error!;
    }
    final name = changes.name;
    if (name == null) {
      return _nameMissing();
    }

    final createdAt = now();
    var project = Project(
      id: generateId(),
      name: name,
      createdAt: createdAt,
      updatedAt: createdAt,
    );
    final description = changes.description;
    if (description != null) {
      project = project.withDescription(description, createdAt);
    }
    await repository.saveProject(project);
    return jsonResponse(HttpStatus.created, project.toJson());
  }

  Future<Response> _changeProject(Request request, String id) async {
    final project = await _findActiveProject(id);
    if (project == null) {
      return _projectNotFound(id);
    }
    final reading = await _readChanges(request);
    final changes = reading.changes;
    if (changes == null) {
      return reading.error!;
    }
    if (changes.isEmpty) {
      return errorResponse(
        HttpStatus.badRequest,
        'Body must contain "$_nameField" or "$_descriptionField".',
      );
    }

    final changedAt = now();
    var changedProject = project;
    final name = changes.name;
    if (name != null) {
      changedProject = changedProject.withName(name, changedAt);
    }
    final description = changes.description;
    if (description != null) {
      changedProject = changedProject.withDescription(description, changedAt);
    }
    await repository.saveProject(changedProject);
    return jsonResponse(HttpStatus.ok, changedProject.toJson());
  }

  Future<_ChangesReading> _readChanges(Request request) async {
    final body = await readJsonObject(request);
    if (body == null) {
      return _ChangesReading.failed(
        errorResponse(
          HttpStatus.badRequest,
          'Request body must be a JSON object.',
        ),
      );
    }

    String? name;
    if (body.containsKey(_nameField)) {
      final rawName = body[_nameField];
      if (rawName is! String || rawName.trim().isEmpty) {
        return _ChangesReading.failed(_nameMissing());
      }
      name = rawName.trim();
    }

    String? description;
    if (body.containsKey(_descriptionField)) {
      final rawDescription = body[_descriptionField];
      if (rawDescription is! String) {
        return _ChangesReading.failed(
          errorResponse(
            HttpStatus.badRequest,
            'Field "$_descriptionField" must be a string.',
          ),
        );
      }
      description = rawDescription.trim();
      final descriptionError = findProjectDescriptionError(description);
      if (descriptionError != null) {
        return _ChangesReading.failed(
          errorResponse(HttpStatus.badRequest, descriptionError),
        );
      }
    }
    return _ChangesReading.read(
      _ProjectChanges(name: name, description: description),
    );
  }

  Response _nameMissing() {
    return errorResponse(
      HttpStatus.badRequest,
      'Field "$_nameField" must be a non-empty string.',
    );
  }

  Future<Response> _deleteProject(Request request, String id) async {
    final project = await _findActiveProject(id);
    if (project == null) {
      return _projectNotFound(id);
    }

    await repository.saveProject(project.delete(now()));
    return Response(HttpStatus.noContent);
  }

  Future<Project?> _findActiveProject(String id) async {
    final project = await repository.findProject(id);
    if (project == null) {
      return null;
    }
    if (project.isDeleted) {
      return null;
    }
    return project;
  }

  Response _projectNotFound(String id) {
    return errorResponse(HttpStatus.notFound, 'Project "$id" does not exist.');
  }
}

/// Champs d'un projet lus dans le corps d'une requête : `null` quand le
/// champ est absent.
class _ProjectChanges {
  const _ProjectChanges({required this.name, required this.description});

  final String? name;
  final String? description;

  bool get isEmpty {
    return name == null && description == null;
  }
}

/// Changements lus dans une requête, ou la réponse d'erreur à renvoyer.
class _ChangesReading {
  const _ChangesReading.read(_ProjectChanges this.changes) : error = null;

  const _ChangesReading.failed(Response this.error) : changes = null;

  final _ProjectChanges? changes;
  final Response? error;
}
