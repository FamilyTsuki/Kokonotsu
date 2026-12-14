const _idKey = 'id';
const _titleKey = 'title';
const _doneKey = 'done';

/// Une tâche à cocher.
class Task {
  const Task({required this.id, required this.title, required this.done});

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

    return Task(id: id, title: title, done: done);
  }

  final String id;
  final String title;
  final bool done;

  Map<String, Object?> toData() {
    return {_idKey: id, _titleKey: title, _doneKey: done};
  }
}
