import 'dart:async';

import 'reminder_checker.dart';

const reminderHourVariable = 'KOKONOTSU_REMINDER_HOUR';
const reminderCheckInterval = Duration(minutes: 15);
const _defaultReminderHour = 8;
const _lastHour = 23;

/// Heure des rappels lue dans l'environnement, 8 h par défaut.
int readReminderHour(Map<String, String> environment) {
  final value = environment[reminderHourVariable];
  if (value == null || value.isEmpty) {
    return _defaultReminderHour;
  }
  final hour = int.tryParse(value);
  if (hour == null || hour < 0 || hour > _lastHour) {
    throw ArgumentError(
      '$reminderHourVariable must be an hour between 0 and $_lastHour, '
      'got "$value".',
    );
  }
  return hour;
}

/// Vérifie les rappels tout de suite, puis à intervalle régulier.
Timer startReminderChecks(
  ReminderChecker checker, {
  required void Function(String message) log,
}) {
  Future<void> runCheck() async {
    try {
      final sentCount = await checker.check();
      if (sentCount > 0) {
        log('Sent $sentCount deadline reminder(s).');
      }
    } on Exception catch (error) {
      log('Deadline reminder check failed: $error');
    }
  }

  void runOnTick(Timer timer) {
    runCheck();
  }

  runCheck();
  return Timer.periodic(reminderCheckInterval, runOnTick);
}
