import 'package:args/command_runner.dart';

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
}
