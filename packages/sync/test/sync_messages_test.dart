import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_sync/kokonotsu_sync.dart';
import 'package:test/test.dart';

final changedAt = DateTime.utc(2026, 12, 14, 9);

final project = Project(
  id: 'project-1',
  name: 'Kokonotsu',
  createdAt: changedAt,
  updatedAt: changedAt,
);

final block = Block(
  id: 'block-1',
  projectId: 'project-1',
  type: 'tasks',
  position: 0,
  schemaVersion: 1,
  data: {'tasks': []},
  updatedAt: changedAt,
);

void main() {
  test('a request survives a round trip through json', () {
    final request = SyncRequest(since: 4, projects: [project], blocks: [block]);

    final restored = SyncRequest.fromJson(request.toJson());

    expect(restored.since, 4);
    expect(restored.projects.single.name, 'Kokonotsu');
    expect(restored.blocks.single.data, {'tasks': <Object?>[]});
  });

  test('a response survives a round trip through json', () {
    final response = SyncResponse(
      changeNumber: 12,
      projects: [project],
      blocks: [block],
    );

    final restored = SyncResponse.fromJson(response.toJson());

    expect(restored.changeNumber, 12);
    expect(restored.projects.single.id, 'project-1');
    expect(restored.blocks.single.id, 'block-1');
  });

  test('rejects a request without change number', () {
    void read() {
      SyncRequest.fromJson({'projects': [], 'blocks': []});
    }

    expect(read, throwsFormatException);
  });

  test('rejects a request whose projects are not a list', () {
    void read() {
      SyncRequest.fromJson({'since': 0, 'projects': 'nope', 'blocks': []});
    }

    expect(read, throwsFormatException);
  });

  test('explains which item is invalid', () {
    void read() {
      SyncRequest.fromJson({
        'since': 0,
        'projects': [
          project.toJson(),
          {'id': 'project-2'},
        ],
        'blocks': [],
      });
    }

    expect(
      read,
      throwsA(
        isA<FormatException>().having(
          readMessage,
          'message',
          'Item 1 of "projects" is not valid.',
        ),
      ),
    );
  });
}

String readMessage(FormatException error) {
  return error.message;
}
