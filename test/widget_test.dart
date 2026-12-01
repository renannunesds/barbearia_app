import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:barbearia_app/main.dart';
import 'package:barbearia_app/viewmodels/auth_viewmodel.dart';

void main() {
  testWidgets('Verifica inicializacao do app', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthViewModel(),
        child: const BarbeariaApp(),
      ),
    );
    expect(find.text('Barbearia - Login'), findsOneWidget);
  });
}
