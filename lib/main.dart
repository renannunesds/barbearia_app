import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/app_routes.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/barbeiro_viewmodel.dart';
import 'viewmodels/catalogo_viewmodel.dart';
import 'viewmodels/perfil_viewmodel.dart';
import 'views/auth/cadastro_page.dart';
import 'views/auth/login_page.dart';
import 'views/cliente/home_cliente_page.dart';
import 'views/cliente/perfil_page.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => PerfilViewModel()),
        ChangeNotifierProvider(create: (_) => BarbeiroViewModel()),
        ChangeNotifierProvider(create: (_) => CatalogoViewModel()),
        // Daniel adicionará: AgendamentoViewModel, PagamentoViewModel
        // Ryan adicionará: BarbeiroViewModel, CatalogoViewModel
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

        // Placeholders para Daniel (substituir pelas telas reais depois)
        AppRoutes.novoAgendamento: (_) => const _EmConstrucaoPage(titulo: 'Novo Agendamento (Daniel)'),
        AppRoutes.historicoCliente: (_) => const _EmConstrucaoPage(titulo: 'Histórico (Daniel)'),
        AppRoutes.pagamentoCliente: (_) => const _EmConstrucaoPage(titulo: 'Pagamento (Daniel)'),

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