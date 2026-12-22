import 'package:kokonotsu_core/kokonotsu_core.dart';

const _notesKey = 'notes';
const _notesSinceKey = 'notes_since';
const _sinceKey = 'since';
const _changeNumberKey = 'change_number';
const _projectsKey = 'projects';
const _blocksKey = 'blocks';

/// Ce qu'un appareil envoie : ses changements, et le dernier numéro de
/// changement qu'il a reçu du serveur.
class SyncRequest {
  const SyncRequest({
    required this.since,
    this.notesSince,
    required this.projects,
    required this.blocks,
    this.notes = const [],
    this.supportsNotes = true,
  });

  factory SyncRequest.fromJson(Map<String, Object?> json) {
    final since = json[_sinceKey];
    if (since is! int || since < 0) {
      throw const FormatException(
        'Field "$_sinceKey" must be a positive integer.',
      );
    }
    final notesSince = json[_notesSinceKey] ?? since;
    if (notesSince is! int || notesSince < 0) {
      throw const FormatException('Invalid notes cursor.');
    }
    return SyncRequest(
      notesSince: notesSince,
      since: since,
      projects: _readItems(json, _projectsKey, Project.fromJson),
      supportsNotes: json.containsKey(_notesKey),
      notes: _readNotes(json),
      blocks: _readItems(json, _blocksKey, Block.fromJson),
    );
  }

  final int since;
  final int? notesSince;
  final List<Project> projects;
  final List<Block> blocks;
  final List<Note> notes;
  final bool supportsNotes;

  Map<String, Object?> toJson() {
    return {
      _sinceKey: since,
      if (supportsNotes) _notesSinceKey: notesSince ?? since,
      _projectsKey: _writeProjects(projects),
      _blocksKey: _writeBlocks(blocks),
      if (supportsNotes) _notesKey: [for (final note in notes) note.toJson()],
    };
  }
}

/// Ce que le serveur renvoie : tout ce qui a changé depuis le numéro reçu,
/// et le numéro à envoyer la prochaine fois.
class SyncResponse {
  const SyncResponse({
    required this.changeNumber,
    required this.projects,
    required this.blocks,
    this.notes = const [],
    this.supportsNotes = true,
  });

  factory SyncResponse.fromJson(Map<String, Object?> json) {
    final changeNumber = json[_changeNumberKey];
    if (changeNumber is! int) {
      throw const FormatException(
        'Field "$_changeNumberKey" must be an integer.',
      );
    }
    return SyncResponse(
      changeNumber: changeNumber,
      projects: _readItems(json, _projectsKey, Project.fromJson),
      supportsNotes: json.containsKey(_notesKey),
      notes: _readNotes(json),
      blocks: _readItems(json, _blocksKey, Block.fromJson),
    );
  }

  final int changeNumber;
  final List<Project> projects;
  final List<Block> blocks;
  final List<Note> notes;
  final bool supportsNotes;

  Map<String, Object?> toJson() {
    return {
      _changeNumberKey: changeNumber,
      _projectsKey: _writeProjects(projects),
      _blocksKey: _writeBlocks(blocks),
      if (supportsNotes) _notesKey: [for (final note in notes) note.toJson()],
    };
  }
}

List<T> _readItems<T>(
  Map<String, Object?> json,
  String key,
  T Function(Map<String, Object?> itemJson) readItem,
) {
  final rawItems = json[key];
  if (rawItems is! List) {
    throw FormatException('Field "$key" must be a list.');
  }

  final items = <T>[];
  for (var index = 0; index < rawItems.length; index++) {
    items.add(_readItem(rawItems[index], key, index, readItem));
  }
  return items;
}

T _readItem<T>(
  Object? rawItem,
  String key,
  int index,
  T Function(Map<String, Object?> itemJson) readItem,
) {
  final invalidItem = FormatException('Item $index of "$key" is not valid.');
  if (rawItem is! Map<String, Object?>) {
    throw invalidItem;
  }
  try {
    return readItem(rawItem);
  } on TypeError {
    throw invalidItem;
  } on FormatException {
    throw invalidItem;
  }
}

List<Map<String, Object?>> _writeProjects(List<Project> projects) {
  final projectsJson = <Map<String, Object?>>[];
  for (final project in projects) {
    projectsJson.add(project.toJson());
  }
  return projectsJson;
}

List<Map<String, Object?>> _writeBlocks(List<Block> blocks) {
  final blocksJson = <Map<String, Object?>>[];
  for (final block in blocks) {
    blocksJson.add(block.toJson());
  }
  return blocksJson;
}

List<Note> _readNotes(Map<String, Object?> json) {
  if (!json.containsKey(_notesKey)) {
    return const [];
  }
  return _readItems(json, _notesKey, Note.fromJson);
}
