import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

import 'connector.dart';

void main() {
  late Connector remote;
  setUp(() async {
    remote = Connector();
    await remote.start((request) => Response.ok('[]'));
  });

  test('la découverte annonce la ressource et le serveur OAuth', () async {
    final response = await remote.get('/mcp');
    expect(response.statusCode, 401);
    expect(
      response.headers['www-authenticate'],
      contains('$origin/.well-known/oauth-protected-resource/mcp'),
    );
    final metadata = await decode(
      await remote.get('/.well-known/oauth-protected-resource/mcp'),
    );
    expect(metadata['resource'], '$origin/mcp');
    final oauth = await decode(
      await remote.get('/.well-known/oauth-authorization-server'),
    );
    expect(oauth['code_challenge_methods_supported'], ['S256']);
  });

  test('sans configuration, les routes privées restent protégées', () async {
    final disabled = Connector();
    await disabled.start((request) => Response.ok('[]'), address: null);
    expect(
      (await disabled.get('/.well-known/oauth-authorization-server'))
          .statusCode,
      401,
    );
  });

  test('la redirection et la ressource doivent être enregistrées', () async {
    for (final field in ['redirect_uri', 'resource']) {
      final result = await remote.get(
        '/oauth/authorize',
        query: {...consentRequest, field: 'https://example.org'},
      );
      expect(result.statusCode, 400);
    }
  });

  test('un refus ne renvoie aucun code', () async {
    final response = await remote.consent(decision: 'deny');
    final redirect = Uri.parse(response.headers['location']!);
    expect(redirect.queryParameters['error'], 'access_denied');
    expect(redirect.queryParameters.containsKey('code'), isFalse);
  });

  test('la connexion exige le formulaire et le mot de passe', () async {
    expect(
      (await remote.form('authorize', {'decision': 'allow'})).statusCode,
      403,
    );
    expect((await remote.consent(password: 'incorrect')).statusCode, 403);
  });

  test('le code exige la preuve PKCE et ne sert qu’une fois', () async {
    expect(
      (await remote.exchange(
        await remote.code(),
        proof: '${verifier}a',
      )).statusCode,
      400,
    );
    final code = await remote.code();
    expect((await remote.exchange(code)).statusCode, 200);
    expect((await remote.exchange(code)).statusCode, 400);
  });

  test('le code expire après une minute', () async {
    final code = await remote.code();
    remote.time = remote.time.add(const Duration(minutes: 1));
    expect((await remote.exchange(code)).statusCode, 400);
  });

  test(
    'le jeton donne accès aux outils et reste distinct de la session REST',
    () async {
      final token = (await remote.login())['access_token'] as String;
      expect((await remote.get('/projects', token: token)).statusCode, 401);
      final init = await decode(
        await remote.rpc(
          token,
          'initialize',
          params: {'protocolVersion': '2025-06-18'},
        ),
      );
      expect((init['result'] as Map)['protocolVersion'], '2025-06-18');
      expect(
        (await remote.rpc(
          token,
          'notifications/initialized',
          notify: true,
        )).statusCode,
        202,
      );
      final listing = await decode(await remote.rpc(token, 'tools/list'));
      expect(
        (listing['result'] as Map)['tools'],
        contains(containsPair('name', 'create_project_plan')),
      );
      expect(await remote.tool(token, 'list_projects', {}), isEmpty);
      expect((await remote.get('/mcp', token: token)).statusCode, 405);
    },
  );

  test(
    'le renouvellement remplace les jetons et la révocation coupe la connexion',
    () async {
      final login = await remote.login();
      final token = login['access_token'] as String;
      remote.time = remote.time.add(const Duration(hours: 1));
      expect((await remote.rpc(token, 'ping')).statusCode, 401);
      final refresh = {
        'client_id': 'kokonotsu',
        'grant_type': 'refresh_token',
        'refresh_token': login['refresh_token'] as String,
      };
      final fresh = await decode(await remote.form('token', refresh));
      expect((await remote.form('token', refresh)).statusCode, 400);
      final next = fresh['access_token'] as String;
      expect((await remote.rpc(next, 'ping')).statusCode, 200);
      await remote.form('revoke', {
        'client_id': 'kokonotsu',
        'token': fresh['refresh_token'] as String,
      });
      expect((await remote.rpc(next, 'ping')).statusCode, 401);
    },
  );
}
