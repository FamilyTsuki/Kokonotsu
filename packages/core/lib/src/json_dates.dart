DateTime readDate(Object? value) {
  return DateTime.parse(value as String);
}

DateTime? readOptionalDate(Object? value) {
  if (value == null) {
    return null;
  }
  return readDate(value);
}

String? writeOptionalDate(DateTime? date) {
  if (date == null) {
    return null;
  }
  return date.toIso8601String();
}
