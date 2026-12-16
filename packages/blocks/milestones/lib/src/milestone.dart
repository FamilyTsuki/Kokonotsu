import 'package:kokonotsu_core/kokonotsu_core.dart';

const _idKey = 'id';
const _titleKey = 'title';
const _reachedKey = 'reached';
const _targetKey = 'target';

/// Une grande étape d'un projet.
class Milestone {
  const Milestone({
    required this.id,
    required this.title,
    required this.reached,
    this.target,
  });

  factory Milestone.fromData(Object? data, int index) {
    if (data is! Map) {
      throw FormatException('Milestone $index must be an object.');
    }

    final id = data[_idKey];
    if (id is! String) {
      throw FormatException(
        'Milestone $index: field "$_idKey" must be a string.',
      );
    }

    final title = data[_titleKey];
    if (title is! String) {
      throw FormatException(
        'Milestone $index: field "$_titleKey" must be a string.',
      );
    }

    final reached = data[_reachedKey];
    if (reached is! bool) {
      throw FormatException(
        'Milestone $index: field "$_reachedKey" must be a boolean.',
      );
    }

    return Milestone(
      id: id,
      title: title,
      reached: reached,
      target: _readTarget(data, index),
    );
  }

  static DueDate? _readTarget(Map<Object?, Object?> data, int index) {
    final target = data[_targetKey];
    if (target == null) {
      return null;
    }
    if (target is! String) {
      throw FormatException(
        'Milestone $index: field "$_targetKey" must be a string.',
      );
    }
    try {
      return DueDate.parse(target);
    } on FormatException catch (error) {
      throw FormatException('Milestone $index: ${error.message}');
    }
  }

  final String id;
  final String title;
  final bool reached;

  /// Date à laquelle l'étape devrait être atteinte, ou `null`.
  final DueDate? target;

  Milestone withReached(bool newReached) {
    return Milestone(id: id, title: title, reached: newReached, target: target);
  }

  Milestone withTarget(DueDate? newTarget) {
    return Milestone(id: id, title: title, reached: reached, target: newTarget);
  }

  Map<String, Object?> toData() {
    final data = <String, Object?>{
      _idKey: id,
      _titleKey: title,
      _reachedKey: reached,
    };
    final targetDate = target;
    if (targetDate != null) {
      data[_targetKey] = targetDate.toIso();
    }
    return data;
  }
}
