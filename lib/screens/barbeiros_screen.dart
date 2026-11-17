import 'package:flutter/material.dart';

class BarbeirosScreen extends StatelessWidget {
  const BarbeirosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Barbeiros')),
      body: const Center(child: Text('Lista de Barbeiros')),
    );
  }
}