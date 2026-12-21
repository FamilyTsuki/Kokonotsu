import 'package:kokonotsu_core/kokonotsu_core.dart';

const _idKey = 'id';
const _titleKey = 'title';
const _doneKey = 'done';
const _dueKey = 'due';

/// Une tâche à cocher.
class Task {
  const Task({
    required this.id,
    required this.title,
    required this.done,
    this.due,
  });

  factory Task.fromData(Object? data, int index) {
    if (data is! Map) {
      throw FormatException('Task $index must be an object.');
    }

    final id = data[_idKey];
    if (id is! String) {
      throw FormatException('Task $index: field "$_idKey" must be a string.');
    }

    final title = data[_titleKey];
    if (title is! String) {
      throw FormatException(
        'Task $index: field "$_titleKey" must be a string.',
      );
    }

    final done = data[_doneKey];
    if (done is! bool) {
      throw FormatException(
        'Task $index: field "$_doneKey" must be a boolean.',
      );
    }

    return Task(id: id, title: title, done: done, due: _readDue(data, index));
  }

  static DueDate? _readDue(Map<Object?, Object?> data, int index) {
    final due = data[_dueKey];
    if (due == null) {
      return null;
    }
    if (due is! String) {
      throw FormatException('Task $index: field "$_dueKey" must be a string.');
    }
    try {
      return DueDate.parse(due);
    } on FormatException catch (error) {
      throw FormatException('Task $index: ${error.message}');
    }
  }

  final String id;
  final String title;
  final bool done;

  /// Jour d'échéance, ou `null` s'il n'y en a pas.
  final DueDate? due;

  Task withDone(bool newDone) {
    return Task(id: id, title: title, done: newDone, due: due);
  }

  Task withTitle(String newTitle) {
    return Task(id: id, title: newTitle, done: done, due: due);
  }

  Task withDue(DueDate? newDue) {
    return Task(id: id, title: title, done: done, due: newDue);
  }

  Map<String, Object?> toData() {
    final data = <String, Object?>{
      _idKey: id,
      _titleKey: title,
      _doneKey: done,
    };
    final dueDate = due;
    if (dueDate != null) {
      data[_dueKey] = dueDate.toIso();
    }
    return data;
  }
}
