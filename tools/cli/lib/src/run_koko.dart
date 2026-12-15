import 'package:args/command_runner.dart';
import 'package:http/http.dart' as http;
import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import 'cli_exception.dart';
import 'commands/create_command.dart';
import 'commands/projects_command.dart';
import 'commands/show_command.dart';
import 'commands/task_command.dart';
import 'koko_context.dart';

const successExitCode = 0;
const failureExitCode = 1;
const usageExitCode = 64;

/// Lance la commande `koko` décrite par [arguments] et renvoie le code de sortie.
Future<int> runKoko(
  List<String> arguments, {
  required ApiClient Function() connect,
  required StringSink output,
  required StringSink errors,
}) async {
  final context = KokoContext(
    connect: connect,
    registry: _buildRegistry(),
    output: output,
  );
  final runner = _buildRunner(context);

  try {
    await runner.run(arguments);
    return successExitCode;
  } on UsageException catch (error) {
    errors.writeln(error);
    return usageExitCode;
  } on ClientConfigException catch (error) {
    errors.writeln(error.message);
    return failureExitCode;
  } on CliException catch (error) {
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

CommandRunner<void> _buildRunner(KokoContext context) {
  final runner = CommandRunner<void>(
    'koko',
    'Suivre l\'avancement des projets Kokonotsu.',
  );
  runner.addCommand(ProjectsCommand(context));
  runner.addCommand(ShowCommand(context));
  runner.addCommand(CreateCommand(context));
  runner.addCommand(TaskCommand(context));
  return runner;
}

BlockRegistry _buildRegistry() {
  final registry = BlockRegistry();
  registry.register(const TasksBlockType());
  return registry;
}
