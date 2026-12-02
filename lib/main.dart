import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/app_routes.dart';
import 'viewmodels/agendamento_viewmodel.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/barbeiro_viewmodel.dart';
import 'viewmodels/catalogo_viewmodel.dart';
import 'viewmodels/pagamento_viewmodel.dart';
import 'viewmodels/perfil_viewmodel.dart';
import 'views/auth/cadastro_page.dart';
import 'views/auth/login_page.dart';
import 'views/cliente/historico_page.dart';
import 'views/cliente/home_cliente_page.dart';
import 'views/cliente/novo_agendamento_page.dart';
import 'views/cliente/pagamento_page.dart';
import 'views/cliente/perfil_page.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => PerfilViewModel()),
        ChangeNotifierProvider(create: (_) => BarbeiroViewModel()),
        ChangeNotifierProvider(create: (_) => CatalogoViewModel()),
        ChangeNotifierProvider(create: (_) => AgendamentoViewModel()),
        ChangeNotifierProvider(create: (_) => PagamentoViewModel()),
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

        // Placeholders para Ryan (substituir pelas telas reais depois)
        AppRoutes.agendaBarbeiro: (_) => const _EmConstrucaoPage(titulo: 'Agenda Barbeiro (Ryan)'),
        AppRoutes.gestaoCatalogo: (_) => const _EmConstrucaoPage(titulo: 'Gestão Catálogo (Ryan)'),
      },
    );
  }
}

class _EmConstrucaoPage extends StatelessWidget {
  final String titulo;
  const _EmConstrucaoPage({required this.titulo});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: Center(child: Text('Módulo "$titulo" em desenvolvimento')),
    );
  }
}