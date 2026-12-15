import 'koko_command.dart';

const _titleOption = 'title';

/// `koko notify <message>` : envoie une notification sur les canaux du serveur.
class NotifyCommand extends KokoCommand {
  NotifyCommand(super.context) {
    argParser.addOption(
      _titleOption,
      abbr: 't',
      help: 'Titre de la notification (« Kokonotsu » par défaut).',
    );
  }

  @override
  String get name {
    return 'notify';
  }

  @override
  String get description {
    return 'Envoie une notification (ntfy, Discord, Telegram).';
  }

  @override
  String get invocation {
    return 'koko notify [--title <titre>] <message>';
  }

  @override
  Future<void> run() async {
    final message = readRemainingArguments(0, 'message');
    final title = argResults!.option(_titleOption);
    final sentChannels = await context.connect().apiClient.sendNotification(
      message: message,
      title: title,
    );
    context.output.writeln('Notification envoyée : ${sentChannels.join(', ')}');
  }
}
