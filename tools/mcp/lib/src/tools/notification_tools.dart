import 'package:dart_mcp/server.dart';
import 'package:kokonotsu_client/kokonotsu_client.dart';

import 'kokonotsu_tool.dart';

const _messageArgument = 'message';
const _titleArgument = 'title';

/// Outil pour m'envoyer une notification.
List<KokonotsuTool> buildNotificationTools(ApiClient apiClient) {
  Future<Object?> notify(ToolArguments arguments) async {
    final sentChannels = await apiClient.sendNotification(
      message: arguments.readString(_messageArgument),
      title: arguments.readOptionalString(_titleArgument),
    );
    return {'sent': sentChannels};
  }

  return [
    KokonotsuTool(
      definition: Tool(
        name: 'notify',
        description:
            'M\'envoie une notification (téléphone, Discord, Telegram). '
            'À utiliser pour un travail long terminé ou une question bloquante.',
        inputSchema: Schema.object(
          properties: {
            _messageArgument: Schema.string(description: 'Texte du message.'),
            _titleArgument: Schema.string(
              description: 'Titre court, « Kokonotsu » par défaut.',
            ),
          },
          required: [_messageArgument],
        ),
      ),
      action: notify,
    ),
  ];
}
