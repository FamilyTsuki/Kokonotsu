import 'package:args/command_runner.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import '../koko_context.dart';

/// Base des commandes `koko` : accès au contexte et aux arguments.
abstract class KokoCommand extends Command<void> {
  KokoCommand(this.context);

  final KokoContext context;

  /// Argument positionnel [index], ou une erreur d'usage s'il manque.
  String readArgument(int index, String argumentName) {
    final arguments = argResults!.rest;
    if (arguments.length <= index) {
      throw UsageException('Argument <$argumentName> manquant.', usage);
    }
    return arguments[index];
  }

  /// Tous les arguments à partir de [index], joints par des espaces.
  String readRemainingArguments(int index, String argumentName) {
    final arguments = argResults!.rest;
    if (arguments.length <= index) {
      throw UsageException('Argument <$argumentName> manquant.', usage);
    }
    return arguments.sublist(index).join(' ');
  }

  /// Lit une date `AAAA-MM-JJ`, ou une erreur d'usage si elle est mal écrite.
  DueDate parseDueDate(String text) {
    try {
      return DueDate.parse(text);
    } on FormatException {
      throw UsageException(
        'Date « $text » invalide : utiliser le format 2026-12-31.',
        usage,
      );
    }
  }
}
