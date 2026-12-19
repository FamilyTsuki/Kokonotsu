import '../progress/request_errors.dart';
import 'github_payload.dart';
import 'hook_message.dart';

const githubEventHeader = 'x-github-event';
const _pushEvent = 'push';
const _pullRequestEvent = 'pull_request';
const _releaseEvent = 'release';
const _closedAction = 'closed';
const _publishedAction = 'published';
const _branchRefPrefix = 'refs/heads/';

/// Note à écrire pour l'événement GitHub [event], ou `null` s'il n'intéresse
/// pas le journal (ping, push sans commit, PR fermée sans fusion...).
HookMessage? githubEventMessage(String? event, Map<String, Object?> payload) {
  switch (event) {
    case _pushEvent:
      return _pushMessage(payload);
    case _pullRequestEvent:
      return _pullRequestMessage(payload);
    case _releaseEvent:
      return _releaseMessage(payload);
  }
  return null;
}

HookMessage? _pushMessage(Map<String, Object?> payload) {
  final ref = payload.readText('ref');
  if (!ref.startsWith(_branchRefPrefix)) {
    return null;
  }
  final commits = payload.readList('commits');
  if (commits.isEmpty) {
    return null;
  }

  final branch = ref.substring(_branchRefPrefix.length);
  final commitTitles = <String>[];
  for (final commit in commits) {
    commitTitles.add(_commitTitle(commit));
  }
  return HookMessage(
    title:
        '${_repositoryName(payload)} : ${_commitCount(commits.length)} '
        'sur $branch',
    text: commitTitles.join('\n'),
  );
}

HookMessage? _pullRequestMessage(Map<String, Object?> payload) {
  if (payload.readText('action') != _closedAction) {
    return null;
  }
  final pullRequest = payload.readObject('pull_request');
  if (!pullRequest.readBool('merged')) {
    return null;
  }

  final number = pullRequest.readInt('number');
  return HookMessage(
    title: '${_repositoryName(payload)} : PR #$number fusionnée',
    text:
        '${pullRequest.readText('title')}\n${pullRequest.readText('html_url')}',
  );
}

HookMessage? _releaseMessage(Map<String, Object?> payload) {
  if (payload.readText('action') != _publishedAction) {
    return null;
  }
  final release = payload.readObject('release');
  final tag = release.readText('tag_name');
  final lines = <String>[];
  final name = release.readOptionalText('name');
  if (name.isNotEmpty && name != tag) {
    lines.add(name);
  }
  lines.add(release.readText('html_url'));
  return HookMessage(
    title: '${_repositoryName(payload)} : version $tag publiée',
    text: lines.join('\n'),
  );
}

String _repositoryName(Map<String, Object?> payload) {
  return payload.readObject('repository').readText('full_name');
}

/// Première ligne du message d'un commit.
String _commitTitle(Object? commit) {
  if (commit is! Map<String, Object?>) {
    throw const InvalidRequestException('GitHub commits must be objects.');
  }
  return commit.readText('message').split('\n').first;
}

String _commitCount(int count) {
  if (count == 1) {
    return '1 commit';
  }
  return '$count commits';
}
