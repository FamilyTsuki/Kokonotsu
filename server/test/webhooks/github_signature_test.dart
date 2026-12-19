import 'dart:convert';

import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:test/test.dart';

const _secret = "It's a Secret to Everybody";
const _body = 'Hello, World!';
const _signature =
    'sha256=757107ea0eb2509fc211221cce984b8a37570b6d7586c22c46f4379c8b043e17';

void main() {
  test('accepts the example signature from the github documentation', () async {
    final valid = await hasValidGithubSignature(
      body: utf8.encode(_body),
      signature: _signature,
      secret: _secret,
    );

    expect(valid, isTrue);
  });

  test('refuses a body that was changed', () async {
    final valid = await hasValidGithubSignature(
      body: utf8.encode('Hello, World?'),
      signature: _signature,
      secret: _secret,
    );

    expect(valid, isFalse);
  });

  test('refuses another secret', () async {
    final valid = await hasValidGithubSignature(
      body: utf8.encode(_body),
      signature: _signature,
      secret: 'koko_other',
    );

    expect(valid, isFalse);
  });

  test('refuses a missing signature', () async {
    final valid = await hasValidGithubSignature(
      body: utf8.encode(_body),
      signature: null,
      secret: _secret,
    );

    expect(valid, isFalse);
  });
}
