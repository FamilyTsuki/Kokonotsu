import 'package:kokonotsu_core/kokonotsu_core.dart';

import 'request_errors.dart';

/// Texte obligatoire et non vide, sans espaces autour.
String readRequiredText(Map<String, Object?> body, String field) {
  final value = body[field];
  if (value is! String || value.trim().isEmpty) {
    throw InvalidRequestException('Field "$field" must be a non-empty string.');
  }
  return value.trim();
}

/// Texte facultatif, vide s'il est absent.
String readOptionalText(Map<String, Object?> body, String field) {
  final value = body[field];
  if (value == null) {
    return '';
  }
  if (value is! String) {
    throw InvalidRequestException('Field "$field" must be a string.');
  }
  return value.trim();
}

/// Booléen, ou `null` s'il est absent.
bool? readOptionalBool(Map<String, Object?> body, String field) {
  final value = body[field];
  if (value == null) {
    return null;
  }
  if (value is! bool) {
    throw InvalidRequestException('Field "$field" must be a boolean.');
  }
  return value;
}

/// Date `AAAA-MM-JJ`, ou `null` si le champ est absent ou vaut `null`.
DueDate? readOptionalDate(Map<String, Object?> body, String field) {
  final value = body[field];
  if (value == null) {
    return null;
  }
  if (value is! String) {
    throw InvalidRequestException('Field "$field" must be a date string.');
  }
  try {
    return DueDate.parse(value);
  } on FormatException catch (error) {
    throw InvalidRequestException('Field "$field": ${error.message}');
  }
}

/// Refuse un corps qui ne contient aucun des champs [fields].
void requireOneOf(Map<String, Object?> body, List<String> fields) {
  for (final field in fields) {
    if (body.containsKey(field)) {
      return;
    }
  }
  throw InvalidRequestException(
    'Request body must contain at least one of: ${fields.join(', ')}.',
  );
}
