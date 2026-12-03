import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_routes.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/barbeiro_viewmodel.dart';
import 'gestao_catalogo_page.dart';

class AgendaBarbeiroPage extends StatefulWidget {
  const AgendaBarbeiroPage({super.key});

  @override
  State<AgendaBarbeiroPage> createState() => _AgendaBarbeiroPageState();
}

class _AgendaBarbeiroPageState extends State<AgendaBarbeiroPage> {
  int _indiceAtual = 0;
  final DateTime _dataSelecionada = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _carregarDados();
    });
  }

  void _carregarDados() {
    final usuario = context.read<AuthViewModel>().usuarioLogado;
    if (usuario?.id != null) {
      context.read<BarbeiroViewModel>().carregarAgenda(
            usuario!.id.toString(),
            data: _dataSelecionada,
          );
    }
  }

  void _abrirModalNovoBarbeiro() {
    final nomeCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final telCtrl = TextEditingController();
    final senhaCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cadastrar Novo Barbeiro'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nomeCtrl, decoration: const InputDecoration(labelText: 'Nome')),
              TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'E-mail')),
              TextField(controller: telCtrl, decoration: const InputDecoration(labelText: 'Telefone')),
              TextField(
                controller: senhaCtrl,
                decoration: const InputDecoration(labelText: 'Senha (mín. 6 caracteres)'),
                obscureText: true,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final vm = context.read<BarbeiroViewModel>();
              final ok = await vm.cadastrarBarbeiro(
                nome: nomeCtrl.text.trim(),
                email: emailCtrl.text.trim(),
                telefone: telCtrl.text.trim(),
                senha: senhaCtrl.text,
              );
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(ok ? 'Barbeiro cadastrado!' : (vm.erro ?? 'Erro ao cadastrar')),
                  ),
                );
              }
            },
            child: const Text('Cadastrar'),
          ),
        ],
      ),
    );
  }

  Widget _buildAbaAgenda() {
    final vm = context.watch<BarbeiroViewModel>();
    final dataFormatada =
        '${_dataSelecionada.day.toString().padLeft(2, '0')}/${_dataSelecionada.month.toString().padLeft(2, '0')}/${_dataSelecionada.year}';

    return Column(
      children: [
        Container(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Data: $dataFormatada', style: const TextStyle(fontWeight: FontWeight.w500)),
              TextButton.icon(
                onPressed: _carregarDados,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Atualizar'),
              ),
            ],
          ),
        ),
        Expanded(
          child: vm.isLoading
              ? const Center(child: CircularProgressIndicator())
              : vm.agendaDoDia.isEmpty
                  ? const Center(child: Text('Nenhum agendamento para esta data.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: vm.agendaDoDia.length,
                      itemBuilder: (context, index) {
                        final item = vm.agendaDoDia[index];
                        final cliente = item['clienteNome'] ?? item['cliente']?['nome'] ?? 'Cliente';
                        final servico = item['servicoNome'] ?? item['servico']?['nome'] ?? 'Serviço';
                        final horario = item['dataHora'] ?? item['horario'] ?? '';

                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.schedule),
                            title: Text('$cliente - $servico'),
                            subtitle: Text(horario.toString()),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildAbaEquipe() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.groups, size: 64, color: Colors.brown),
            const SizedBox(height: 16),
            const Text(
              'Gerenciamento da Equipe',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Adicione novos barbeiros ao sistema.', textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _abrirModalNovoBarbeiro,
              icon: const Icon(Icons.person_add),
              label: const Text('Cadastrar Novo Barbeiro'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titulos = ['Agenda do Barbeiro', 'Gestão de Catálogo', 'Equipe'];

    return Scaffold(
      appBar: AppBar(
        title: Text(titulos[_indiceAtual]),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sair',
            onPressed: () {
              context.read<AuthViewModel>().logout();
              Navigator.pushReplacementNamed(context, AppRoutes.login);
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _indiceAtual,
        children: [
          _buildAbaAgenda(),
          const GestaoCatalogoPage(),
          _buildAbaEquipe(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _indiceAtual,
        onTap: (index) => setState(() => _indiceAtual = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Agenda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.storefront),
            label: 'Catálogo',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Equipe',
          ),
        ],
      ),
    );
  }
}
