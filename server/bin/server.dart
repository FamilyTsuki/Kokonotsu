import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';
import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';
import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';
import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';

const _hostVariable = 'KOKONOTSU_HOST';
const _portVariable = 'KOKONOTSU_PORT';
const _releasesDirectoryVariable = 'KOKONOTSU_RELEASES_DIR';
const _defaultReleasesDirectory = 'releases';
const _passwordVariable = 'KOKONOTSU_PASSWORD';
const _defaultPort = 8080;

Future<void> main() async {
  final pool = openDatabasePool(
    DatabaseConfig.fromEnvironment(Platform.environment),
  );
  await runMigrations(pool, migrations);

  final tokenRepository = PostgresAccessTokenRepository(pool);
  final tokenIssuer = TokenIssuer(
    repository: tokenRepository,
    generateId: generateUuidV4,
    now: currentUtcTime,
  );
  final passwordCheck = await PasswordCheck.fromPassword(
    readPassword(),
    algorithm: recommendedPasswordAlgorithm,
  );

  final projectRepository = PostgresProjectRepository(pool);
  final blockRepository = PostgresBlockRepository(pool);
  final blockRegistry = BlockRegistry();
  blockRegistry.register(const TasksBlockType());
  blockRegistry.register(const MilestonesBlockType());
  blockRegistry.register(const JournalBlockType());
  blockRegistry.register(const LinksBlockType());

  final notificationInbox = PostgresNotificationInbox(pool);
  final notifier = Notifier([
    InboxChannel(inbox: notificationInbox, now: currentUtcTime),
    ...buildNotificationChannels(Platform.environment, http.Client()),
  ]);

  final router = Router();
  ProjectRoutes(
    repository: projectRepository,
    generateId: generateUuidV4,
    now: currentUtcTime,
  ).register(router);
  BlockRoutes(
    projectRepository: projectRepository,
    blockRepository: blockRepository,
    registry: blockRegistry,
    generateId: generateUuidV4,
    now: currentUtcTime,
  ).register(router);
  AuthRoutes(
    passwordCheck: passwordCheck,
    tokenIssuer: tokenIssuer,
    repository: tokenRepository,
    now: currentUtcTime,
  ).register(router);
  TokenRoutes(
    tokenIssuer: tokenIssuer,
    repository: tokenRepository,
    now: currentUtcTime,
  ).register(router);
  NotificationRoutes(notifier, inbox: notificationInbox).register(router);
  final projectBlocks = ProjectBlocks(
    projectRepository: projectRepository,
    blockRepository: blockRepository,
    generateId: generateUuidV4,
    now: currentUtcTime,
  );
  ProgressRoutes(
    projectBlocks: projectBlocks,
    registry: blockRegistry,
  ).register(router);
  TaskRoutes(projectBlocks).register(router);
  MilestoneRoutes(projectBlocks).register(router);
  JournalRoutes(projectBlocks).register(router);
  LinkRoutes(projectBlocks).register(router);
  final webhookRepository = PostgresWebhookRepository(pool);
  WebhookRoutes(
    repository: webhookRepository,
    projectBlocks: projectBlocks,
    generateId: generateUuidV4,
    generateSecret: generateTokenSecret,
    now: currentUtcTime,
  ).register(router);
  HookRoutes(
    repository: webhookRepository,
    projectBlocks: projectBlocks,
    notifier: notifier,
  ).register(router);
  ReleaseRoutes(
    store: FileReleaseStore(readReleasesDirectory()),
    now: currentUtcTime,
  ).register(router);
  SyncRoutes(
    projectRepository: projectRepository,
    blockRepository: blockRepository,
    incomingChanges: IncomingChanges(
      projectRepository: projectRepository,
      blockRepository: blockRepository,
      registry: blockRegistry,
    ),
  ).register(router);

  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(AccessTokenGuard(tokenRepository).call)
      .addHandler(router.call);

  final server = await shelf_io.serve(handler, readAddress(), readPort());
  stdout.writeln(
    'Kokonotsu server listening on http://localhost:${server.port}',
  );
  printNotificationChannels(notifier);

  final reminderChecker = ReminderChecker(
    projectRepository: projectRepository,
    blockRepository: blockRepository,
    reminderLog: PostgresReminderLog(pool),
    notifier: notifier,
    now: DateTime.now,
    reminderHour: readReminderHour(Platform.environment),
  );
  startReminderChecks(reminderChecker, log: print);
}

void printNotificationChannels(Notifier notifier) {
  if (!notifier.hasChannels) {
    stdout.writeln('No notification channel configured.');
    return;
  }
  final names = <String>[];
  for (final channel in notifier.channels) {
    names.add(channel.name);
  }
  stdout.writeln('Notification channels: ${names.join(', ')}');
}

DateTime currentUtcTime() {
  return DateTime.now().toUtc();
}

String readPassword() {
  final password = Platform.environment[_passwordVariable];
  if (password == null || password.isEmpty) {
    throw StateError('Environment variable $_passwordVariable is missing.');
  }
  return password;
}

/// Adresse d'écoute : `localhost` par défaut, `0.0.0.0` dans un conteneur.
InternetAddress readAddress() {
  final value = Platform.environment[_hostVariable];
  if (value == null || value.isEmpty) {
    return InternetAddress.loopbackIPv4;
  }
  final address = InternetAddress.tryParse(value);
  if (address == null) {
    throw ArgumentError('$_hostVariable must be an IP address, got "$value".');
  }
  return address;
}

/// Dossier où le serveur garde l'APK publié.
Directory readReleasesDirectory() {
  final value = Platform.environment[_releasesDirectoryVariable];
  if (value == null || value.isEmpty) {
    return Directory(_defaultReleasesDirectory);
  }
  return Directory(value);
}

int readPort() {
  final value = Platform.environment[_portVariable];
  if (value == null) {
    return _defaultPort;
  }
  final port = int.tryParse(value);
  if (port == null) {
    throw ArgumentError('$_portVariable must be a number, got "$value".');
  }
  return port;
}
