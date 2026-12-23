import 'package:shelf/shelf.dart';

import '../auth/password_check.dart';
import '../auth/token_secret.dart';
import 'oauth_config.dart';
import 'oauth_grants.dart';

const _cookieName = '__Host-koko-consent';
const _lifetime = Duration(minutes: 5);
const _maxForms = 128;
const _attemptWindow = Duration(minutes: 1);
const _maxAttempts = 6;
final _challenge = RegExp(r'^[A-Za-z0-9_-]{43}$');

typedef _Consent = ({String challenge, String state, DateTime expires});

class Consent {
  Consent(this.config, this.password, this.grants);

  final OAuthConfig config;
  final PasswordCheck password;
  final OAuthGrants grants;
  final _forms = <String, _Consent>{};
  final _attempts = <DateTime>[];

  Response show(Request request) {
    final query = request.url.queryParameters;
    final challenge = query['code_challenge'] ?? '';
    final state = query['state'] ?? '';
    if (!config.accepts(query) ||
        query['redirect_uri'] != callback ||
        query['response_type'] != 'code' ||
        query['code_challenge_method'] != 'S256' ||
        !_challenge.hasMatch(challenge) ||
        state.isEmpty ||
        state.length > 4096 ||
        request.url.queryParametersAll.values.any(
          (values) => values.length != 1,
        )) {
      return Response.badRequest(body: 'Demande de connexion invalide.');
    }
    final now = grants.now();
    _forms.removeWhere((_, form) => !form.expires.isAfter(now));
    if (_forms.length >= _maxForms) {
      _forms.remove(_forms.keys.first);
    }
    final nonce = generateTokenSecret();
    _forms[nonce] = (
      challenge: challenge,
      state: state,
      expires: now.add(_lifetime),
    );
    return Response.ok(
      _page(nonce),
      headers: {
        'content-type': 'text/html; charset=utf-8',
        'set-cookie':
            '$_cookieName=$nonce; Secure; HttpOnly; SameSite=Strict; Path=/; Max-Age=${_lifetime.inSeconds}',
        'content-security-policy':
            "default-src 'none'; style-src 'unsafe-inline'; frame-ancestors 'none'; base-uri 'none'; form-action 'self' $callback",
        'x-frame-options': 'DENY',
      },
    );
  }

  Future<Response> submit(Request request, Map<String, String> fields) async {
    final nonce = fields['nonce'];
    final cookies = request.headers['cookie']?.split(';') ?? [];
    if (request.headers['origin'] != config.origin ||
        nonce == null ||
        !cookies.any((cookie) => cookie.trim() == '$_cookieName=$nonce')) {
      return Response.forbidden('Connexion refusée.');
    }
    final form = _forms.remove(nonce);
    final now = grants.now();
    if (form == null || !form.expires.isAfter(now)) {
      return Response.badRequest(
        body: 'Demande expirée. Relance la connexion.',
      );
    }
    final parameters = {'state': form.state};
    if (fields['decision'] != 'allow') {
      parameters['error'] = 'access_denied';
    } else {
      _attempts.removeWhere((time) => now.difference(time) >= _attemptWindow);
      if (_attempts.length >= _maxAttempts) {
        return Response(429, body: 'Réessaie dans une minute.');
      }
      _attempts.add(now);
      final candidate = fields['password'] ?? '';
      if (candidate.isEmpty || !await password.matches(candidate)) {
        return Response.forbidden(
          'Mot de passe incorrect. Relance la connexion.',
        );
      }
      parameters['code'] = grants.issueCode(form.challenge);
    }
    final destination = Uri.parse(callback)
        .replace(queryParameters: parameters);
    return Response.seeOther(
      destination,
      headers: {
        'set-cookie':
            '$_cookieName=; Secure; HttpOnly; SameSite=Strict; Path=/; Max-Age=0',
      },
    );
  }
}

String _page(String nonce) =>
    '''
<!doctype html>
<html lang="fr"><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Connexion à Kokonotsu</title>
<style>
body{background:#eef2e5;color:#193e30;font:1rem/1.5 system-ui;margin:6vh auto;padding:1rem;max-width:28rem}
main{background:#fffef6;border-radius:20px;padding:1.6rem}
h1{font: bold 1.65rem Georgia}input,button{box-sizing:border-box;font:inherit;width:100%;border:1px solid #35634b;border-radius:10px;padding:.7rem;margin:.5rem 0}
button{color:white;background:#23543d;cursor:pointer}button:last-child{background:transparent;color:#193e30}
</style>
<main><strong>Kokonotsu</strong>
<h1>Autoriser Claude à accéder à tes projets ?</h1>
<p>Claude pourra lire, créer, modifier et supprimer des projets, gérer leurs contenus et envoyer des notifications. Cet accès dure au maximum 30 jours.</p>
<form action="$authorizePath" method="post">
<input type="hidden" name="nonce" value="$nonce">
<label>Mot de passe Kokonotsu<input type="password" name="password" autocomplete="current-password" required></label>
<button name="decision" value="allow">Autoriser Claude</button>
<button name="decision" value="deny" formnovalidate>Refuser</button>
</form></main></html>''';
