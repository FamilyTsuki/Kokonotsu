import 'package:args/command_runner.dart';
import 'package:http/http.dart' as http;
import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_client/kokonotsu_client.dart';

import 'blocks/journal/journal_command.dart';
import 'blocks/links/link_command.dart';
import 'blocks/milestones/milestone_command.dart';
import 'blocks/tasks/task_command.dart';
import 'commands/create_command.dart';
import 'commands/delete_command.dart';
import 'commands/next_command.dart';
import 'commands/notify_command.dart';
import 'commands/projects_command.dart';
import 'commands/rename_command.dart';
import 'commands/show_command.dart';
import 'koko_context.dart';

const successExitCode = 0;
const failureExitCode = 1;
const usageExitCode = 64;

/// Lance la commande `koko` décrite par [arguments] et renvoie le code de sortie.
Future<int> runKoko(
  List<String> arguments, {
  required ProjectActions Function() connect,
  required StringSink output,
  required StringSink errors,
}) async {
  final runner = _buildRunner(KokoContext(connect: connect, output: output));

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

CommandRunner<void> _buildRunner(KokoContext context) {
  final runner = CommandRunner<void>(
    'koko',
    'Suivre l\'avancement des projets Kokonotsu.',
  );
  runner.addCommand(ProjectsCommand(context));
  runner.addCommand(ShowCommand(context));
  runner.addCommand(NextCommand(context));
  runner.addCommand(CreateCommand(context));
  runner.addCommand(RenameCommand(context));
  runner.addCommand(DeleteCommand(context));
  runner.addCommand(TaskCommand(context));
  runner.addCommand(MilestoneCommand(context));
  runner.addCommand(JournalCommand(context));
  runner.addCommand(LinkCommand(context));
  runner.addCommand(NotifyCommand(context));
  return runner;
}
