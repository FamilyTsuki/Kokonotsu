import '../progress/request_errors.dart';

/// Lecture des champs d'un événement GitHub, qui refuse un événement mal
/// formé avec une [InvalidRequestException].
extension GithubPayload on Map<String, Object?> {
  Map<String, Object?> readObject(String field) {
    final value = this[field];
    if (value is! Map<String, Object?>) {
      throw InvalidRequestException('GitHub field "$field" must be an object.');
    }
    return value;
  }

  List<Object?> readList(String field) {
    final value = this[field];
    if (value is! List<Object?>) {
      throw InvalidRequestException('GitHub field "$field" must be a list.');
    }
    return value;
  }

  String readText(String field) {
    final value = this[field];
    if (value is! String) {
      throw InvalidRequestException('GitHub field "$field" must be a string.');
    }
    return value;
  }

  /// Texte, vide si le champ est absent ou vaut `null`.
  String readOptionalText(String field) {
    if (this[field] == null) {
      return '';
    }
    return readText(field);
  }

  bool readBool(String field) {
    final value = this[field];
    if (value is! bool) {
      throw InvalidRequestException('GitHub field "$field" must be a boolean.');
    }
    return value;
  }

  int readInt(String field) {
    final value = this[field];
    if (value is! int) {
      throw InvalidRequestException('GitHub field "$field" must be a number.');
    }
    return value;
  }
}
