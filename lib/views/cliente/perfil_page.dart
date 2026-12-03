import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_routes.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/catalogo_viewmodel.dart';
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
  final _servicosSelecionados = <int>{};

  @override
  void initState() {
    super.initState();
    final usuario = context.read<AuthViewModel>().usuarioLogado;
    _nomeController = TextEditingController(text: usuario?.nome ?? '');
    _emailController = TextEditingController(text: usuario?.email ?? '');
    _telefoneController = TextEditingController(text: usuario?.telefone ?? '');

    if (usuario == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).pushReplacementNamed(AppRoutes.login);
      });
      return;
    }

    if (usuario.perfil.toUpperCase() == 'BARBEIRO') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final catalogoVm = context.read<CatalogoViewModel>();
        if (catalogoVm.servicos.isEmpty) {
          catalogoVm.carregarCatalogo();
        }
      });
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _telefoneController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  void _voltar() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }

    final usuario = context.read<AuthViewModel>().usuarioLogado;
    final rotaFallback = usuario == null
        ? AppRoutes.login
        : (usuario.perfil.toUpperCase() == 'BARBEIRO'
            ? AppRoutes.agendaBarbeiro
            : AppRoutes.historicoCliente);

    Navigator.of(context).pushReplacementNamed(rotaFallback);
  }

  Future<void> _salvar() async {
    if (_senhaController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Informe sua senha para confirmar as alterações.'),
        ),
      );
      return;
    }

    final authVM = context.read<AuthViewModel>();
    final perfilVM = context.read<PerfilViewModel>();
    final atual = authVM.usuarioLogado;
    if (atual == null) return;

    final isBarbeiro = atual.perfil.toUpperCase() == 'BARBEIRO';
    if (isBarbeiro && _servicosSelecionados.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecione pelo menos 1 serviço!'),
        ),
      );
      return;
    }

    final editado = atual.copyWith(
      nome: _nomeController.text.trim(),
      email: _emailController.text.trim(),
      telefone: _telefoneController.text.trim(),
      senha: _senhaController.text,
    );

    final resultado = await perfilVM.atualizarPerfil(
      editado,
      servicos: isBarbeiro ? _servicosSelecionados.toList() : const [],
    );

    if (!mounted) return;
    if (resultado != null) {
      authVM.atualizarUsuarioLocal(resultado);
      _senhaController.clear();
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
    final usuario = context.watch<AuthViewModel>().usuarioLogado;
    final isBarbeiro = usuario?.perfil.toUpperCase() == 'BARBEIRO';
    final servicos = isBarbeiro
        ? context.watch<CatalogoViewModel>().servicos
        : const [];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Voltar',
          onPressed: _voltar,
        ),
        title: const Text('Meu Perfil'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nomeController,
              decoration: const InputDecoration(labelText: 'Nome'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'E-mail'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _telefoneController,
              decoration: const InputDecoration(labelText: 'Telefone'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _senhaController,
              decoration: const InputDecoration(
                labelText: 'Digite sua senha para confirmar',
              ),
              obscureText: true,
            ),
            if (isBarbeiro) ...[
              const SizedBox(height: 20),
              const Text(
                'Meus Serviços (selecione ao menos 1):',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (servicos.isEmpty)
                const Text(
                  'Nenhum serviço cadastrado no catálogo.',
                  style: TextStyle(color: Colors.redAccent),
                )
              else
                ...servicos.map((s) {
                  final idInt = int.tryParse(s.id.toString());
                  if (idInt == null) return const SizedBox.shrink();
                  final marcado = _servicosSelecionados.contains(idInt);

                  return CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(s.nome),
                    value: marcado,
                    onChanged: (val) {
                      setState(() {
                        if (val == true) {
                          _servicosSelecionados.add(idInt);
                        } else {
                          _servicosSelecionados.remove(idInt);
                        }
                      });
                    },
                  );
                }),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _salvar,
                child: isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Salvar Alterações'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}