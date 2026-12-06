import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/app_routes.dart';
import 'core/cache_service.dart';
import 'repositories/agendamento_repository.dart';
import 'repositories/auth_repository.dart';
import 'repositories/catalogo_repository.dart';
import 'repositories/venda_repository.dart';
import 'services/auth_service.dart';
import 'services/venda_service.dart';
import 'viewmodels/agendamento_viewmodel.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/barbeiro_viewmodel.dart';
import 'viewmodels/catalogo_viewmodel.dart';
import 'viewmodels/pagamento_viewmodel.dart';
import 'viewmodels/perfil_viewmodel.dart';
import 'viewmodels/venda_viewmodel.dart';
import 'views/auth/cadastro_page.dart';
import 'views/auth/login_page.dart';
import 'views/barbeiro/agenda_barbeiro_page.dart';
import 'views/barbeiro/gestao_catalogo_page.dart';
import 'views/cliente/historico_page.dart';
import 'views/cliente/home_cliente_page.dart';
import 'views/cliente/novo_agendamento_page.dart';
import 'views/cliente/pagamento_page.dart';
import 'views/cliente/perfil_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final cacheService = CacheService();
  final authService = AuthService();
  final authRepository = AuthRepository(authService, cacheService);
  final agendamentoRepository = AgendamentoRepository();
  final vendaService = VendaService();
  final vendaRepository = VendaRepository(vendaService);
  final catalogoRepository = CatalogoRepository();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel(authRepository)),
        ChangeNotifierProvider(create: (_) => PerfilViewModel()),
        ChangeNotifierProvider(create: (_) => BarbeiroViewModel()),
        ChangeNotifierProvider(
          create: (_) => CatalogoViewModel(repository: catalogoRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => AgendamentoViewModel(repository: agendamentoRepository),
        ),
        ChangeNotifierProvider(create: (_) => PagamentoViewModel()),
        ChangeNotifierProvider(
          create: (_) => VendaViewModel(vendaRepository, catalogoRepository),
        ),
      ],
      child: const BarbeariaApp(),
    ),
  );
}

class BarbeariaApp extends StatelessWidget {
  const BarbeariaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Barbearia App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.brown,
        useMaterial3: true,
      ),
      initialRoute: AppRoutes.login,
      routes: {
        // Módulo Renan (Base, Auth, Home, Perfil)
        AppRoutes.login: (_) => const LoginPage(),
        AppRoutes.cadastro: (_) => const CadastroPage(),
        AppRoutes.homeCliente: (_) => const HomeClientePage(),
        AppRoutes.perfilCliente: (_) => const PerfilPage(),

        // Módulo Daniel (Agendamento, Histórico e Pagamento)
        AppRoutes.novoAgendamento: (_) => const NovoAgendamentoPage(),
        AppRoutes.historicoCliente: (_) => const HistoricoPage(),
        AppRoutes.pagamentoCliente: (_) => const PagamentoPage(),

        // Módulo Ryan (Agenda e Catálogo do Barbeiro)
        AppRoutes.agendaBarbeiro: (_) => const AgendaBarbeiroPage(),
        AppRoutes.gestaoCatalogo: (_) => const GestaoCatalogoPage(),
      },
    );
  }
}