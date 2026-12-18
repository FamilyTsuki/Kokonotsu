import 'package:kokonotsu_core/kokonotsu_core.dart';

const _dayWidth = 2;
const _timeWidth = 2;

/// Date affichée à l'utilisateur, par exemple « 20/12/2026 ».
String formatDate(DueDate date) {
  final day = '${date.day}'.padLeft(_dayWidth, '0');
  final month = '${date.month}'.padLeft(_dayWidth, '0');
  return '$day/$month/${date.year}';
}

/// Moment affiché à l'utilisateur dans son heure locale, par exemple
/// « 20/12/2026 à 09:05 ».
String formatMoment(DateTime moment) {
  final localMoment = moment.toLocal();
  final day = formatDate(DueDate.fromDateTime(localMoment));
  final hour = '${localMoment.hour}'.padLeft(_timeWidth, '0');
  final minute = '${localMoment.minute}'.padLeft(_timeWidth, '0');
  return '$day à $hour:$minute';
}

/// Une chose pas terminée dont la [date] est passée.
bool isLate(DueDate? date, {required bool finished, required DueDate today}) {
  if (date == null || finished) {
    return false;
  }
  return date.compareTo(today) < 0;
}
