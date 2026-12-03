import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_routes.dart';
import '../../viewmodels/auth_viewmodel.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  String _perfilSelecionado = 'CLIENTE'; // 'CLIENTE' ou 'BARBEIRO'

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    final authVM = context.read<AuthViewModel>();
    final sucesso = await authVM.login(
      _emailController.text,
      _senhaController.text,
      perfil: _perfilSelecionado,
    );

    if (!mounted) return;
    if (sucesso) {
      final perfilAtual = authVM.usuarioLogado?.perfil ?? _perfilSelecionado;
      final rota = perfilAtual == 'BARBEIRO'
          ? AppRoutes.agendaBarbeiro
          : AppRoutes.homeCliente;
      Navigator.pushReplacementNamed(context, rota);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(authVM.erro ?? 'Erro ao entrar')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthViewModel>().isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Barbearia - Login')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'CLIENTE',
                  label: Text('Cliente'),
                  icon: Icon(Icons.person_outline),
                ),
                ButtonSegment(
                  value: 'BARBEIRO',
                  label: Text('Barbeiro'),
                  icon: Icon(Icons.content_cut),
                ),
              ],
              selected: {_perfilSelecionado},
              onSelectionChanged: (novoValor) {
                setState(() {
                  _perfilSelecionado = novoValor.first;
                });
              },
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'E-mail'),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _senhaController,
              decoration: const InputDecoration(labelText: 'Senha'),
              obscureText: true,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _entrar,
                child: isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Entrar'),
              ),
            ),
            if (_perfilSelecionado == 'CLIENTE')
              TextButton(
                onPressed: () => Navigator.pushNamed(context, AppRoutes.cadastro),
                child: const Text('Não tem conta? Cadastre-se'),
              ),
          ],
        ),
      ),
    );
  }
}