import 'package:kokonotsu_server/kokonotsu_server.dart';
import 'package:test/test.dart';

final uuidV4Pattern = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

void main() {
  test('generates a valid version 4 uuid', () {
    expect(generateUuidV4(), matches(uuidV4Pattern));
  });

  test('generates a different id each time', () {
    expect(generateUuidV4(), isNot(generateUuidV4()));
  });
}
