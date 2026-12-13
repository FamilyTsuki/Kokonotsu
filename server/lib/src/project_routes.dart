import 'dart:io';

import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'json_http.dart';
import 'project_repository.dart';

const _nameField = 'name';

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

  Router get router {
    final router = Router();
    router.get('/projects', _listProjects);
    router.get('/projects/<id>', _getProject);
    router.post('/projects', _createProject);
    router.delete('/projects/<id>', _deleteProject);
    return router;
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
    final body = await readJsonObject(request);
    if (body == null) {
      return errorResponse(
        HttpStatus.badRequest,
        'Request body must be a JSON object.',
      );
    }

    final name = body[_nameField];
    if (name is! String || name.trim().isEmpty) {
      return errorResponse(
        HttpStatus.badRequest,
        'Field "$_nameField" must be a non-empty string.',
      );
    }

    final createdAt = now();
    final project = Project(
      id: generateId(),
      name: name.trim(),
      createdAt: createdAt,
      updatedAt: createdAt,
    );
    await repository.saveProject(project);
    return jsonResponse(HttpStatus.created, project.toJson());
  }

  Future<Response> _deleteProject(Request request, String id) async {
    final project = await _findActiveProject(id);
    if (project == null) {
      return _projectNotFound(id);
    }

    final deletedAt = now();
    final deletedProject = Project(
      id: project.id,
      name: project.name,
      createdAt: project.createdAt,
      updatedAt: deletedAt,
      deletedAt: deletedAt,
    );
    await repository.saveProject(deletedProject);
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
