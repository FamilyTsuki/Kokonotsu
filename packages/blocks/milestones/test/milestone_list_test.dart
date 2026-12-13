import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';
import 'package:test/test.dart';

Map<String, Object?> milestoneData(String id, {bool reached = false}) {
  return {'id': id, 'title': 'Milestone $id', 'reached': reached};
}

void main() {
  test('reads milestones from block data', () {
    final list = MilestoneList.fromData({
      'milestones': [
        milestoneData('1', reached: true),
        {
          'id': '2',
          'title': 'Release',
          'reached': false,
          'target': '2026-12-31',
        },
      ],
    });

    expect(list.milestones, hasLength(2));
    expect(list.milestones.first.reached, isTrue);
    expect(list.milestones.first.target, isNull);
    expect(list.milestones.last.title, 'Release');
    expect(list.milestones.last.target, const DueDate(2026, 12, 31));
  });

  test('writes the same data it reads', () {
    final data = {
      'milestones': [
        milestoneData('1'),
        {
          'id': '2',
          'title': 'Release',
          'reached': true,
          'target': '2027-01-15',
        },
      ],
    };

    expect(MilestoneList.fromData(data).toData(), data);
  });

  test('progress is the share of reached milestones', () {
    final list = MilestoneList.fromData({
      'milestones': [
        milestoneData('1', reached: true),
        milestoneData('2'),
        milestoneData('3'),
        milestoneData('4'),
      ],
    });

    expect(list.reachedCount, 1);
    expect(list.progress, 0.25);
  });

  test('an empty list has no progress', () {
    expect(MilestoneList.fromData({'milestones': []}).progress, isNull);
  });

  test('rejects data without a milestone list', () {
    void read() {
      MilestoneList.fromData({'milestones': 'nope'});
    }

    expect(read, throwsFormatException);
  });

  test('rejects a milestone without a boolean reached field', () {
    void read() {
      MilestoneList.fromData({
        'milestones': [
          {'id': '1', 'title': 'Milestone 1', 'reached': 'yes'},
        ],
      });
    }

    expect(read, throwsFormatException);
  });

  test('rejects a target that is not a date', () {
    void read() {
      MilestoneList.fromData({
        'milestones': [
          {
            'id': '1',
            'title': 'Milestone 1',
            'reached': false,
            'target': 'soon',
          },
        ],
      });
    }

    expect(read, throwsFormatException);
  });

  test('adds a milestone after the highest id', () {
    final list = MilestoneList.fromData({
      'milestones': [milestoneData('1'), milestoneData('4')],
    });

    final updated = list.withNewMilestone(
      'Beta',
      target: const DueDate(2027, 2, 1),
    );

    expect(updated.milestones.last.id, '5');
    expect(updated.milestones.last.title, 'Beta');
    expect(updated.milestones.last.reached, isFalse);
    expect(updated.milestones.last.target, const DueDate(2027, 2, 1));
  });

  test('marks a milestone as reached then not reached', () {
    final list = MilestoneList.fromData({
      'milestones': [milestoneData('1'), milestoneData('2')],
    });

    final reached = list.withMilestoneReached('2', reached: true);
    final reopened = reached.withMilestoneReached('2', reached: false);

    expect(reached.findMilestone('2')!.reached, isTrue);
    expect(reached.findMilestone('1')!.reached, isFalse);
    expect(reopened.findMilestone('2')!.reached, isFalse);
  });

  test('sets and removes a target date', () {
    final list = MilestoneList.fromData({
      'milestones': [milestoneData('1')],
    });

    final withTarget = list.withMilestoneTarget('1', const DueDate(2027, 3, 1));
    final withoutTarget = withTarget.withMilestoneTarget('1', null);

    expect(withTarget.findMilestone('1')!.target, const DueDate(2027, 3, 1));
    expect(withoutTarget.findMilestone('1')!.target, isNull);
  });

  test('finds nothing for an unknown id', () {
    final list = MilestoneList.fromData({'milestones': []});

    expect(list.findMilestone('9'), isNull);
  });
}
