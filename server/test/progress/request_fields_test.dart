import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_server/src/progress/request_errors.dart';
import 'package:kokonotsu_server/src/progress/request_fields.dart';
import 'package:test/test.dart';

Matcher invalidRequest(String message) {
  return throwsA(
    isA<InvalidRequestException>().having(
      (error) => error.message,
      'message',
      message,
    ),
  );
}

void main() {
  test('reads a required text without surrounding spaces', () {
    expect(readRequiredText({'title': '  CLI '}, 'title'), 'CLI');
    expect(
      () => readRequiredText({'title': ' '}, 'title'),
      invalidRequest('Field "title" must be a non-empty string.'),
    );
  });

  test('an optional text is empty when missing', () {
    expect(readOptionalText({}, 'text'), '');
    expect(
      () => readOptionalText({'text': 3}, 'text'),
      invalidRequest('Field "text" must be a string.'),
    );
  });

  test('reads an optional boolean', () {
    expect(readOptionalBool({'done': true}, 'done'), isTrue);
    expect(readOptionalBool({}, 'done'), isNull);
    expect(
      () => readOptionalBool({'done': 'yes'}, 'done'),
      invalidRequest('Field "done" must be a boolean.'),
    );
  });

  test('reads an optional date', () {
    expect(
      readOptionalDate({'due': '2026-12-20'}, 'due'),
      const DueDate(2026, 12, 20),
    );
    expect(readOptionalDate({'due': null}, 'due'), isNull);
    expect(
      () => readOptionalDate({'due': 20}, 'due'),
      invalidRequest('Field "due" must be a date string.'),
    );
  });

  test('needs at least one of the fields', () {
    requireOneOf({'done': true}, ['done', 'due']);

    expect(
      () => requireOneOf({}, ['done', 'due']),
      invalidRequest('Request body must contain at least one of: done, due.'),
    );
  });
}
