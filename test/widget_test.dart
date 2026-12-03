import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:barbearia_app/core/cache_service.dart';
import 'package:barbearia_app/main.dart';
import 'package:barbearia_app/repositories/auth_repository.dart';
import 'package:barbearia_app/services/auth_service.dart';
import 'package:barbearia_app/viewmodels/auth_viewmodel.dart';
import 'package:barbearia_app/viewmodels/perfil_viewmodel.dart';

void main() {
  testWidgets('Verifica inicializacao do app', (WidgetTester tester) async {
    final authRepo = AuthRepository(AuthService(), CacheService());

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthViewModel(authRepo)),
          ChangeNotifierProvider(create: (_) => PerfilViewModel()),
        ],
        child: const BarbeariaApp(),
      ),
    );

    expect(find.byType(BarbeariaApp), findsOneWidget);
  });
}