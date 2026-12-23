import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_sync/kokonotsu_sync.dart';

import 'android_release_info.dart';
import 'api_exception.dart';
import 'notification_feed.dart';

part 'note_client.dart';

const _firstErrorStatus = 400;
const _notFoundStatus = 404;
const _androidReleasePath = '/app/android';
const _androidApkPath = '/app/android/kokonotsu.apk';
const _buildQuery = 'build';
const _jsonContentType = 'application/json';
const _passwordField = 'password';
const _tokenField = 'token';
const _nameField = 'name';
const _descriptionField = 'description';
const _typeField = 'type';
const _dataField = 'data';
const _errorField = 'error';
const _titleField = 'title';
const _messageField = 'message';
const _sentField = 'sent';

/// Client de l'API REST du serveur Kokonotsu.
class ApiClient {
  ApiClient({required this.baseUrl, required this.httpClient});

  /// Adresse du serveur, changeable quand on se connecte à un autre.
  Uri baseUrl;
  final http.Client httpClient;
  String? token;

  Future<String> login(String password) async {
    final body = await _send(
      'POST',
      '/auth/login',
      body: {_passwordField: password},
    );
    return (body as Map)[_tokenField] as String;
  }

  Future<void> logout() async {
    await _send('POST', '/auth/logout');
  }

  Future<List<Project>> listProjects() async {
    final body = await _send('GET', '/projects');
    final projects = <Project>[];
    for (final projectJson in body as List) {
      projects.add(Project.fromJson(projectJson as Map<String, Object?>));
    }
    return projects;
  }

  /// Crée un projet, avec sa [description] si elle n'est pas vide.
  Future<Project> createProject(String name, {String description = ''}) async {
    final fields = <String, Object?>{_nameField: name};
    if (description.isNotEmpty) {
      fields[_descriptionField] = description;
    }
    final body = await _send('POST', '/projects', body: fields);
    return Project.fromJson(body as Map<String, Object?>);
  }

  /// Donne au projet [projectId] la description [description] (vide pour
  /// l'effacer).
  Future<Project> describeProject(String projectId, String description) async {
    final body = await _send(
      'PATCH',
      '/projects/$projectId',
      body: {_descriptionField: description},
    );
    return Project.fromJson(body as Map<String, Object?>);
  }

  /// Donne au projet [projectId] le nom [name].
  Future<Project> renameProject(String projectId, String name) async {
    final body = await _send(
      'PATCH',
      '/projects/$projectId',
      body: {_nameField: name},
    );
    return Project.fromJson(body as Map<String, Object?>);
  }

  /// Supprime le projet [projectId] et ses blocs.
  Future<void> deleteProject(String projectId) async {
    await _send('DELETE', '/projects/$projectId');
  }

  Future<List<Block>> listBlocks(String projectId) async {
    final body = await _send('GET', '/projects/$projectId/blocks');
    final blocks = <Block>[];
    for (final blockJson in body as List) {
      blocks.add(Block.fromJson(blockJson as Map<String, Object?>));
    }
    return blocks;
  }

  Future<Block> addBlock(String projectId, String type) async {
    final body = await _send(
      'POST',
      '/projects/$projectId/blocks',
      body: {_typeField: type},
    );
    return Block.fromJson(body as Map<String, Object?>);
  }

  Future<Block> updateBlockData(
    String blockId,
    Map<String, Object?> data,
  ) async {
    final body = await _send(
      'PATCH',
      '/blocks/$blockId',
      body: {_dataField: data},
    );
    return Block.fromJson(body as Map<String, Object?>);
  }

  /// Retire un bloc de son projet.
  Future<void> deleteBlock(String blockId) async {
    await _send('DELETE', '/blocks/$blockId');
  }

  /// Envoie une notification sur les canaux du serveur et renvoie ceux qui l'ont reçue.
  Future<List<String>> sendNotification({
    required String message,
    String? title,
  }) async {
    final body = <String, Object?>{_messageField: message};
    if (title != null) {
      body[_titleField] = title;
    }
    final response = await _send('POST', '/notifications', body: body);
    final sentChannels = <String>[];
    for (final channel in (response as Map)[_sentField] as List) {
      sentChannels.add(channel as String);
    }
    return sentChannels;
  }

  /// Notifications envoyées après la notification numéro [afterNumber].
  Future<NotificationFeed> listNotifications({required int afterNumber}) async {
    final body = await _send('GET', '/notifications?after=$afterNumber');
    return NotificationFeed.fromJson(body);
  }

  Future<SyncResponse> syncNewProject(
    Project project,
    List<Block> blocks,
    List<Note> notes,
  ) {
    return sync(
      SyncRequest(since: 0, projects: [project], blocks: blocks, notes: notes),
    );
  }

  /// Envoie les changements de l'appareil et reçoit ceux qu'il n'a pas encore.
  Future<SyncResponse> sync(SyncRequest request) async {
    final body = await _send('POST', '/sync', body: request.toJson());
    return SyncResponse.fromJson(body as Map<String, Object?>);
  }

  /// Version de l'app Android publiée, ou `null` s'il n'y en a pas encore.
  Future<AndroidReleaseInfo?> readAndroidRelease() async {
    try {
      final body = await _send('GET', _androidReleasePath);
      return AndroidReleaseInfo.fromJson(body as Map<String, Object?>);
    } on ApiException catch (error) {
      if (error.statusCode == _notFoundStatus) {
        return null;
      }
      rethrow;
    }
  }

  /// Adresse de l'APK publié, téléchargeable sans token. Le numéro de build
  /// donne à chaque version sa propre adresse, pour qu'un cache ne serve
  /// jamais l'ancien fichier.
  Uri androidApkUrl(int buildNumber) {
    final url = baseUrl.resolve(_androidApkPath);
    return url.replace(queryParameters: {_buildQuery: '$buildNumber'});
  }

  Future<Object?> _send(String method, String path, {Object? body}) async {
    final request = http.Request(method, baseUrl.resolve(path));
    request.headers['content-type'] = _jsonContentType;
    final currentToken = token;
    if (currentToken != null) {
      request.headers['authorization'] = 'Bearer $currentToken';
    }
    if (body != null) {
      request.body = jsonEncode(body);
    }

    final response = await http.Response.fromStream(
      await httpClient.send(request),
    );
    if (response.statusCode >= _firstErrorStatus) {
      throw ApiException(response.statusCode, _readErrorMessage(response));
    }
    if (response.body.isEmpty) {
      return null;
    }
    return jsonDecode(response.body);
  }

  String _readErrorMessage(http.Response response) {
    final fallbackMessage = 'Server error ${response.statusCode}.';
    final Object? body;
    try {
      body = jsonDecode(response.body);
    } on FormatException {
      return fallbackMessage;
    }
    if (body is! Map) {
      return fallbackMessage;
    }
    final message = body[_errorField];
    if (message is! String) {
      return fallbackMessage;
    }
    return message;
  }
}
