import 'dart:convert';

import 'package:cryptography/cryptography.dart';

import '../auth/constant_time.dart';
import '../auth/token_secret.dart';
import 'oauth_config.dart';

const _codeLifetime = Duration(minutes: 1);
const _accessLifetime = Duration(hours: 1);
const _sessionLifetime = Duration(days: 30);
const _maxSessions = 32;
final _verifier = RegExp(r'^[A-Za-z0-9._~-]{43,128}$');

typedef _Code = ({String challenge, DateTime expires});
typedef _Grant = ({
  String access,
  String refresh,
  DateTime expires,
  DateTime end,
});

class OAuthGrants {
  OAuthGrants(this.now);

  final DateTime Function() now;
  final _codes = <String, _Code>{};
  final _sessions = <_Grant>[];

  void _prune() {
    final time = now();
    _codes.removeWhere((_, code) => !code.expires.isAfter(time));
    _sessions.removeWhere((session) => !session.end.isAfter(time));
  }

  String issueCode(String challenge) {
    _prune();
    if (_codes.length >= _maxSessions) {
      _codes.remove(_codes.keys.first);
    }
    final code = generateTokenSecret();
    _codes[code] = (challenge: challenge, expires: now().add(_codeLifetime));
    return code;
  }

  Future<Map<String, Object>?> exchange(Map<String, String> form) async {
    _prune();
    if (form['grant_type'] == 'refresh_token') {
      return _refresh(form['refresh_token'] ?? '');
    }
    if (form['grant_type'] != 'authorization_code' ||
        form['redirect_uri'] != callback) {
      return null;
    }
    final code = _codes.remove(form['code']);
    final verifier = form['code_verifier'] ?? '';
    if (code == null || !_verifier.hasMatch(verifier)) {
      return null;
    }
    final digest = await Sha256().hash(ascii.encode(verifier));
    final actual = base64Url.encode(digest.bytes).replaceAll('=', '');
    if (!constantTimeEquals(actual.codeUnits, code.challenge.codeUnits)) {
      return null;
    }
    return _issue(now().add(_sessionLifetime));
  }

  Future<Map<String, Object>?> _refresh(String secret) async {
    final hash = await hashTokenSecret(secret);
    final index = _sessions.indexWhere((grant) => grant.refresh == hash);
    if (index < 0) {
      return null;
    }
    final previous = _sessions.removeAt(index);
    return _issue(previous.end);
  }

  Future<Map<String, Object>> _issue(DateTime end) async {
    final access = generateTokenSecret();
    final refresh = generateTokenSecret();
    final expiry = now().add(_accessLifetime);
    var expires = expiry;
    if (end.isBefore(expiry)) {
      expires = end;
    }
    final grant = (
      access: await hashTokenSecret(access),
      refresh: await hashTokenSecret(refresh),
      expires: expires,
      end: end,
    );
    if (_sessions.length >= _maxSessions) {
      _sessions.removeAt(0);
    }
    _sessions.add(grant);
    return {
      'access_token': access,
      'refresh_token': refresh,
      'token_type': 'Bearer',
      'scope': mcpScope,
      'expires_in': expires.difference(now()).inSeconds,
    };
  }

  Future<bool> allows(String? authorization) async {
    const prefix = 'Bearer ';
    if (authorization == null || !authorization.startsWith(prefix)) {
      return false;
    }
    final hash = await hashTokenSecret(authorization.substring(prefix.length));
    _prune();
    return _sessions.any(
      (grant) => grant.access == hash && grant.expires.isAfter(now()),
    );
  }

  Future<void> revoke(String token) async {
    final hash = await hashTokenSecret(token);
    _sessions.removeWhere(
      (grant) => grant.access == hash || grant.refresh == hash,
    );
  }
}
