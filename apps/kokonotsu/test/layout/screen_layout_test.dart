import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/layout/screen_layout.dart';

void main() {
  test('a phone keeps a small margin', () {
    final padding = readableListPadding(400);

    expect(padding.left, 16);
    expect(padding.right, 16);
  });

  test('a wide screen centers the content', () {
    final padding = readableListPadding(1200);

    expect(padding.left, 240);
    expect(1200 - padding.horizontal, readableMaxWidth);
  });
}
