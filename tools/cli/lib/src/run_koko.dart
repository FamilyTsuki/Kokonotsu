import 'package:args/command_runner.dart';
import 'package:http/http.dart' as http;
import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_client/kokonotsu_client.dart';

import 'cli_block.dart';
import 'cli_blocks.dart';
import 'commands/create_command.dart';
import 'commands/delete_command.dart';
import 'commands/describe_command.dart';
import 'commands/next_command.dart';
import 'commands/note_command.dart';
import 'commands/notify_command.dart';
import 'commands/projects_command.dart';
import 'commands/rename_command.dart';
import 'commands/show_command.dart';
import 'koko_context.dart';

const successExitCode = 0;
const failureExitCode = 1;
const usageExitCode = 64;

/// Lance la commande `koko` décrite par [arguments] et renvoie le code de sortie.
///
/// Chacun des [blocks] ajoute ses commandes et sa partie de `koko show`.
Future<int> runKoko(
  List<String> arguments, {
  required ProjectActions Function() connect,
  required StringSink output,
  required StringSink errors,
  List<CliBlock> blocks = cliBlocks,
}) async {
  final runner = _buildRunner(
    KokoContext(connect: connect, output: output),
    blocks,
  );

  try {
    await runner.run(arguments);
    return successExitCode;
  } on UsageException catch (error) {
    errors.writeln(error);
    return usageExitCode;
  } on ClientConfigException catch (error) {
    errors.writeln(error.message);
    return failureExitCode;
  } on ActionException catch (error) {
    errors.writeln(error.message);
    return failureExitCode;
  } on ApiException catch (error) {
    errors.writeln('Erreur du serveur : ${error.message}');
    return failureExitCode;
  } on http.ClientException catch (error) {
    errors.writeln('Serveur injoignable : ${error.message}');
    return failureExitCode;
  }
}

CommandRunner<void> _buildRunner(KokoContext context, List<CliBlock> blocks) {
  final runner = CommandRunner<void>(
    'koko',
    'Suivre l\'avancement des projets Kokonotsu.',
  );
  runner.addCommand(ProjectsCommand(context));
  runner.addCommand(ShowCommand(context, blocks));
  runner.addCommand(NextCommand(context));
  runner.addCommand(NoteCommand(context));
  runner.addCommand(CreateCommand(context));
  runner.addCommand(RenameCommand(context));
  runner.addCommand(DescribeCommand(context));
  runner.addCommand(DeleteCommand(context));
  runner.addCommand(NotifyCommand(context));
  for (final block in blocks) {
    for (final command in block.buildCommands(context)) {
      runner.addCommand(command);
    }
  }
  return runner;
}
