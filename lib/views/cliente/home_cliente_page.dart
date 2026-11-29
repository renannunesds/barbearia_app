import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_routes.dart';
import '../../viewmodels/auth_viewmodel.dart';

class HomeClientePage extends StatelessWidget {
  const HomeClientePage({super.key});

  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<AuthViewModel>().usuarioLogado;

    return Scaffold(
      appBar: AppBar(
        title: Text('Olá, ${usuario?.nome ?? 'Cliente'}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.perfilCliente),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthViewModel>().logout();
              Navigator.pushReplacementNamed(context, AppRoutes.login);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.calendar_today),
              label: const Text('Novo Agendamento'),
              onPressed: () => Navigator.pushNamed(context, AppRoutes.novoAgendamento),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.history),
              label: const Text('Meus Agendamentos / Histórico'),
              onPressed: () => Navigator.pushNamed(context, AppRoutes.historicoCliente),
            ),
          ],
        ),
      ),
    );
  }
}