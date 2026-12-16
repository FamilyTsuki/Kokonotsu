import 'package:args/command_runner.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

import '../koko_context.dart';

/// Mot qui enlève une date, par exemple `koko task due <projet> <id> aucune`.
const noDateWord = 'aucune';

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

  /// Comme [parseDueDate], mais [noDateWord] donne `null`.
  DueDate? parseOptionalDate(String text) {
    if (text == noDateWord) {
      return null;
    }
    return parseDueDate(text);
  }
}
