import 'package:kokonotsu_core/kokonotsu_core.dart';

/// Date au format `AAAA-MM-JJ`, ou `null` sans date.
String? dateText(DueDate? date) {
  if (date == null) {
    return null;
  }
  return date.toIso();
}
