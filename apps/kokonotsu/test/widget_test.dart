import 'package:flutter_test/flutter_test.dart';
import 'package:kokonotsu/main.dart';

void main() {
  testWidgets('shows the empty home screen', (tester) async {
    await tester.pumpWidget(const KokonotsuApp());

    expect(find.text('Kokonotsu'), findsOneWidget);
    expect(find.text('Aucun projet pour le moment.'), findsOneWidget);
  });
}
