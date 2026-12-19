import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:kokonotsu_server/src/progress/request_errors.dart';
import 'package:test/test.dart';

const _repository = {'full_name': 'familytsuki/kokonotsu'};

Map<String, Object?> pushPayload(String ref, List<String> messages) {
  final commits = <Map<String, Object?>>[];
  for (final message in messages) {
    commits.add({'message': message});
  }
  return {'ref': ref, 'commits': commits, 'repository': _repository};
}

Map<String, Object?> pullRequestPayload(String action, {required bool merged}) {
  return {
    'action': action,
    'pull_request': {
      'number': 12,
      'title': 'Add webhooks',
      'html_url': 'https://github.com/familytsuki/kokonotsu/pull/12',
      'merged': merged,
    },
    'repository': _repository,
  };
}

Map<String, Object?> releasePayload(String action, {String? name}) {
  return {
    'action': action,
    'release': {
      'tag_name': 'v1.0.0',
      'name': name,
      'html_url': 'https://github.com/familytsuki/kokonotsu/releases/v1.0.0',
    },
    'repository': _repository,
  };
}

void main() {
  test('a push lists the first line of each commit', () {
    final message = githubEventMessage(
      'push',
      pushPayload('refs/heads/main', [
        'feat(server): add webhooks\n\nLonger description',
        'docs(readme): explain webhooks',
      ]),
    );

    expect(message!.title, 'familytsuki/kokonotsu : 2 commits sur main');
    expect(
      message.text,
      'feat(server): add webhooks\ndocs(readme): explain webhooks',
    );
  });

  test('a push of one commit says so', () {
    final message = githubEventMessage(
      'push',
      pushPayload('refs/heads/feat/webhooks', ['fix: typo']),
    );

    expect(
      message!.title,
      'familytsuki/kokonotsu : 1 commit sur feat/webhooks',
    );
  });

  test('ignores a push without commits', () {
    final message = githubEventMessage(
      'push',
      pushPayload('refs/heads/old-branch', []),
    );

    expect(message, isNull);
  });

  test('ignores a pushed tag', () {
    final message = githubEventMessage(
      'push',
      pushPayload('refs/tags/v1.0.0', ['chore: release']),
    );

    expect(message, isNull);
  });

  test('a merged pull request gives its title and link', () {
    final message = githubEventMessage(
      'pull_request',
      pullRequestPayload('closed', merged: true),
    );

    expect(message!.title, 'familytsuki/kokonotsu : PR #12 fusionnée');
    expect(
      message.text,
      'Add webhooks\nhttps://github.com/familytsuki/kokonotsu/pull/12',
    );
  });

  test('ignores a pull request closed without merging', () {
    final message = githubEventMessage(
      'pull_request',
      pullRequestPayload('closed', merged: false),
    );

    expect(message, isNull);
  });

  test('ignores a pull request that was just opened', () {
    final message = githubEventMessage(
      'pull_request',
      pullRequestPayload('opened', merged: false),
    );

    expect(message, isNull);
  });

  test('a published release gives its name and link', () {
    final message = githubEventMessage(
      'release',
      releasePayload('published', name: 'Première version'),
    );

    expect(message!.title, 'familytsuki/kokonotsu : version v1.0.0 publiée');
    expect(
      message.text,
      'Première version\n'
      'https://github.com/familytsuki/kokonotsu/releases/v1.0.0',
    );
  });

  test('a release without a name only gives its link', () {
    final message = githubEventMessage('release', releasePayload('published'));

    expect(
      message!.text,
      'https://github.com/familytsuki/kokonotsu/releases/v1.0.0',
    );
  });

  test('ignores other events', () {
    expect(githubEventMessage('ping', {'zen': 'Keep it simple.'}), isNull);
    expect(githubEventMessage(null, {}), isNull);
  });

  test('refuses a malformed event', () {
    void read() {
      githubEventMessage('push', {'ref': 'refs/heads/main', 'commits': 'nope'});
    }

    expect(read, throwsA(isA<InvalidRequestException>()));
  });
}
