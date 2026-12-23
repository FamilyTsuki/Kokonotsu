import 'dart:convert';

import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

import '../auth/fast_password_algorithm.dart';

const origin = 'https://kokonotsu.example';
const verifier = 'dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk';
const client = {
  'client_id': 'kokonotsu',
  'redirect_uri': 'https://claude.ai/api/mcp/auth_callback',
  'resource': '$origin/mcp',
};
const consentRequest = {
  ...client,
  'response_type': 'code',
  'code_challenge': 'E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM',
  'code_challenge_method': 'S256',
  'state': 'état de test',
};

Future<Map<String, dynamic>> decode(Response response) async {
  expect(response.statusCode, 200);
  return jsonDecode(await response.readAsString()) as Map<String, dynamic>;
}

class Connector {
  DateTime time = DateTime.utc(2026, 12, 23);
  late final Handler handle;

  Future<void> start(Handler routes, {String? address = origin}) async {
    final password = await PasswordCheck.fromPassword(
      'test',
      algorithm: fastPasswordAlgorithm,
    );
    handle = withRemoteMcp(
      origin: address,
      password: password,
      routes: routes,
      rest: AccessTokenGuard(InMemoryAccessTokenRepository()).call(routes),
      now: () => time,
    );
  }

  Future<Response> get(
    String path, {
    Map<String, String>? query,
    String? token,
  }) async {
    final uri = Uri.parse('$origin$path').replace(queryParameters: query);
    return handle(
      Request(
        'GET',
        uri,
        headers: {if (token != null) 'authorization': 'Bearer $token'},
      ),
    );
  }

  Future<Response> form(
    String path,
    Map<String, String> values, {
    String? cookie,
  }) async {
    return handle(
      Request(
        'POST',
        Uri.parse('$origin/oauth/$path'),
        headers: {
          'content-type': 'application/x-www-form-urlencoded',
          'origin': origin,
          'cookie': ?cookie,
        },
        body: Uri(queryParameters: values).query,
      ),
    );
  }

  Future<Response> consent({
    String password = 'test',
    String decision = 'allow',
  }) async {
    final page = await get('/oauth/authorize', query: consentRequest);
    expect(page.statusCode, 200);
    final cookie = page.headers['set-cookie']!.split(';').first;
    return form('authorize', {
      'password': password,
      'decision': decision,
      'nonce': cookie.split('=').last,
    }, cookie: cookie);
  }

  Future<String> code() async {
    final response = await consent();
    expect(response.statusCode, 303);
    final uri = Uri.parse(response.headers['location']!);
    expect(uri.queryParameters['state'], consentRequest['state']);
    return uri.queryParameters['code']!;
  }

  Future<Response> exchange(String code, {String proof = verifier}) {
    return form('token', {
      ...client,
      'code': code,
      'grant_type': 'authorization_code',
      'code_verifier': proof,
    });
  }

  Future<Map<String, dynamic>> login() async {
    return decode(await exchange(await code()));
  }

  Future<Response> rpc(
    String token,
    String method, {
    Map<String, Object?> params = const {},
    bool notify = false,
  }) async {
    return handle(
      Request(
        'POST',
        Uri.parse('$origin/mcp'),
        headers: {
          'content-type': 'application/json',
          'authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'jsonrpc': '2.0',
          if (!notify) 'id': 1,
          'method': method,
          'params': params,
        }),
      ),
    );
  }

  Future<Object?> tool(
    String token,
    String name,
    Map<String, Object?> arguments,
  ) async {
    final reply = await decode(
      await rpc(
        token,
        'tools/call',
        params: {'name': name, 'arguments': arguments},
      ),
    );
    final result = reply['result'] as Map;
    expect(result['isError'], isNot(true), reason: result.toString());
    final content = result['content'] as List;
    final first = content.first as Map;
    return jsonDecode(first['text'] as String);
  }
}
