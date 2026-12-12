import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:test/test.dart';

import 'support/fake_block_type.dart';

void main() {
  test('a registered type can be found by its id', () {
    final registry = BlockRegistry();
    final tasks = FakeBlockType('tasks');

    registry.register(tasks);

    expect(registry.find('tasks'), same(tasks));
  });

  test('an unknown type is not found', () {
    final registry = BlockRegistry();

    expect(registry.find('unknown'), isNull);
  });

  test('registering the same id twice fails', () {
    final registry = BlockRegistry();
    registry.register(FakeBlockType('tasks'));

    void registerTasksAgain() {
      registry.register(FakeBlockType('tasks'));
    }

    expect(registerTasksAgain, throwsStateError);
  });

  test('lists every registered type', () {
    final registry = BlockRegistry();
    registry.register(FakeBlockType('tasks'));
    registry.register(FakeBlockType('journal'));

    final ids = <String>[];
    for (final type in registry.types) {
      ids.add(type.id);
    }

    expect(ids, ['tasks', 'journal']);
  });
}
