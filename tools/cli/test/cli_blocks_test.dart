import 'package:args/command_runner.dart';
import 'package:kokonotsu_cli/kokonotsu_cli.dart';
import 'package:kokonotsu_client/testing.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:test/test.dart';

import 'support.dart';

class _CounterBlockType implements BlockType {
  const _CounterBlockType();

  @override
  String get id {
    return 'counter';
  }

  @override
  String get displayName {
    return 'Compteur';
  }

  @override
  int get schemaVersion {
    return 1;
  }

  @override
  Map<String, Object?> createInitialData() {
    return {'count': 0};
  }

  @override
  String? findDataError(Map<String, Object?> data) {
    return null;
  }

  @override
  double? computeProgress(Map<String, Object?> data) {
    return null;
  }
}

class _CountCommand extends Command<void> {
  _CountCommand(this.context);

  final KokoContext context;

  @override
  String get name {
    return 'count';
  }

  @override
  String get description {
    return 'Compte.';
  }

  @override
  void run() {
    context.output.writeln('1, 2, 3');
  }
}

class _CounterCliBlock extends CliBlock {
  const _CounterCliBlock();

  @override
  BlockType get type {
    return const _CounterBlockType();
  }

  @override
  List<Command<void>> buildCommands(KokoContext context) {
    return [_CountCommand(context)];
  }

  @override
  void writeDetails(StringSink output, List<Block> blocks) {
    for (final block in blocks) {
      if (block.type == type.id) {
        output.writeln('Compteur : ${block.data['count']}');
      }
    }
  }
}

void main() {
  test('every block type is known to koko', () {
    final registry = buildCliBlockRegistry(cliBlocks);

    for (final typeId in ['tasks', 'milestones', 'journal', 'links']) {
      expect(registry.find(typeId), isNotNull, reason: typeId);
    }
  });

  test('a new block brings its commands', () async {
    final run = await runAgainst(
      FakeServer(),
      ['count'],
      blocks: const [_CounterCliBlock()],
    );

    expect(run.exitCode, successExitCode);
    expect(run.output, '1, 2, 3\n');
  });

  test('a new block shows its content in koko show', () async {
    final server = FakeServer();
    final projectId = server.addProject('Kokonotsu');
    server.addBlock(projectId, 'counter', {'count': 3});

    final run = await runAgainst(
      server,
      ['show', 'Kokonotsu'],
      blocks: const [_CounterCliBlock()],
    );

    expect(run.output, 'Kokonotsu : —\nCompteur : 3\n');
  });
}
