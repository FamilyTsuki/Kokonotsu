import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'action_exception.dart';

/// [description] sans espaces autour, ou une [ActionException] si elle est
/// trop longue.
String checkProjectDescription(String description) {
  final trimmed = description.trim();
  if (findProjectDescriptionError(trimmed) != null) {
    throw const ActionException(
      'La description dépasse $maxProjectDescriptionLength caractères.',
    );
  }
  return trimmed;
}
