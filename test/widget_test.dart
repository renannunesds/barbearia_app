import 'package:flutter_test/flutter_test.dart';
import 'package:barbearia_app/main.dart';

void main() {
  testWidgets('Verifica inicializacao do app', (WidgetTester tester) async {
    await tester.pumpWidget(const BarbeariaApp());
    expect(find.text('Barbearia - Login'), findsOneWidget);
  });
}