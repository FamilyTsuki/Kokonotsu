import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/blocks/app_block.dart';
import 'package:kokonotsu/blocks/app_blocks.dart';
import 'package:kokonotsu/blocks/block_body.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:material_ui/material_ui.dart';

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

class _CounterAppBlock extends AppBlock {
  const _CounterAppBlock();

  @override
  BlockType get type {
    return const _CounterBlockType();
  }

  @override
  Widget buildView(Block block, BlockDataSaver onDataChanged) {
    return Text('Compteur : ${block.data['count']}');
  }
}

Block _block(String type, Map<String, Object?> data) {
  return Block(
    id: 'block-1',
    projectId: 'project-1',
    type: type,
    position: 0,
    schemaVersion: 1,
    data: data,
    updatedAt: DateTime.utc(2026, 12, 14),
  );
}

Future<void> _ignoreData(Map<String, Object?> data) async {}

void main() {
  test('the app knows every block type', () {
    final registry = buildAppBlockRegistry(appBlocks);

    for (final typeId in ['tasks', 'milestones', 'journal', 'links']) {
      expect(registry.find(typeId), isNotNull, reason: typeId);
      expect(findAppBlock(appBlocks, typeId), isNotNull, reason: typeId);
    }
  });

  testWidgets('a new block brings its own view', (tester) async {
    final body = buildBlockBody(
      _block('counter', {'count': 3}),
      _ignoreData,
      blocks: const [_CounterAppBlock()],
    );

    await tester.pumpWidget(MaterialApp(home: Scaffold(body: body)));

    expect(find.text('Compteur : 3'), findsOneWidget);
  });

  test('an unknown block has no view', () {
    final body = buildBlockBody(_block('metrics', {}), _ignoreData);

    expect(body, isNull);
  });
}
