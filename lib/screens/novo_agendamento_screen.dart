import 'package:flutter/material.dart';

class NovoAgendamentoScreen extends StatelessWidget {
  const NovoAgendamentoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Novo Agendamento')),
      body: const Center(child: Text('Formulário de Agendamento')),
    );
  }
}