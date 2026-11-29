import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/perfil_viewmodel.dart';

class PerfilPage extends StatefulWidget {
  const PerfilPage({super.key});

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  late TextEditingController _nomeController;
  late TextEditingController _emailController;
  late TextEditingController _telefoneController;
  final _senhaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final usuario = context.read<AuthViewModel>().usuarioLogado;
    _nomeController = TextEditingController(text: usuario?.nome ?? '');
    _emailController = TextEditingController(text: usuario?.email ?? '');
    _telefoneController = TextEditingController(text: usuario?.telefone ?? '');
  }

  Future<void> _salvar() async {
    final authVM = context.read<AuthViewModel>();
    final perfilVM = context.read<PerfilViewModel>();
    final atual = authVM.usuarioLogado;
    if (atual == null) return;

    final editado = atual.copyWith(
      nome: _nomeController.text.trim(),
      email: _emailController.text.trim(),
      telefone: _telefoneController.text.trim(),
      senha: _senhaController.text,
    );

    final resultado = await perfilVM.atualizarPerfil(editado);
    if (!mounted) return;
    if (resultado != null) {
      authVM.atualizarUsuarioLocal(resultado);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil atualizado com sucesso!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(perfilVM.erro ?? 'Erro ao atualizar')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<PerfilViewModel>().isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Meu Perfil')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(controller: _nomeController, decoration: const InputDecoration(labelText: 'Nome')),
            const SizedBox(height: 12),
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'E-mail')),
            const SizedBox(height: 12),
            TextField(controller: _telefoneController, decoration: const InputDecoration(labelText: 'Telefone')),
            const SizedBox(height: 12),
            TextField(
              controller: _senhaController,
              decoration: const InputDecoration(labelText: 'Nova Senha (obrigatória pela API)'),
              obscureText: true,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _salvar,
                child: isLoading ? const CircularProgressIndicator() : const Text('Salvar Alterações'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}