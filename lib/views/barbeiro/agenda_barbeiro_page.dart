import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_routes.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/barbeiro_viewmodel.dart';
import '../../viewmodels/catalogo_viewmodel.dart';
import 'gestao_catalogo_page.dart';
import 'vendas_barbeiro_page.dart';

class AgendaBarbeiroPage extends StatefulWidget {
  const AgendaBarbeiroPage({super.key});

  @override
  State<AgendaBarbeiroPage> createState() => _AgendaBarbeiroPageState();
}

class _AgendaBarbeiroPageState extends State<AgendaBarbeiroPage> {
  int _indiceAtual = 0;
  DateTime _dataSelecionada = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _carregarDados();
    });
  }

  void _carregarDados() {
    context.read<BarbeiroViewModel>().carregarBarbeiros();
    final usuario = context.read<AuthViewModel>().usuarioLogado;
    if (usuario?.id != null) {
      context.read<BarbeiroViewModel>().carregarAgenda(
        usuario!.id.toString(),
        data: _dataSelecionada,
        barbeiroNome: usuario.nome,
      );
    }
  }

  Future<void> _selecionarData() async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _dataSelecionada,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (escolhida != null) {
      setState(() => _dataSelecionada = escolhida);
      _carregarDados();
    }
  }

  void _abrirModalNovoBarbeiro() {
    final nomeCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final telCtrl = TextEditingController();
    final senhaCtrl = TextEditingController();

    final catalogoVm = context.read<CatalogoViewModel>();
    if (catalogoVm.servicos.isEmpty) {
      catalogoVm.carregarCatalogo();
    }

    final servicosSelecionados = <int>{};

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final servicos = context.watch<CatalogoViewModel>().servicos;

          return AlertDialog(
            title: const Text('Cadastrar Novo Barbeiro'),
            content: SizedBox(
              width: 400,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nomeCtrl,
                      decoration: const InputDecoration(labelText: 'Nome'),
                    ),
                    TextField(
                      controller: emailCtrl,
                      decoration: const InputDecoration(labelText: 'E-mail'),
                    ),
                    TextField(
                      controller: telCtrl,
                      decoration: const InputDecoration(labelText: 'Telefone'),
                    ),
                    TextField(
                      controller: senhaCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Senha (mín. 6 caracteres)',
                      ),
                      obscureText: true,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Serviços (selecione ao menos 1):',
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
                        final marcado = servicosSelecionados.contains(idInt);

                        return CheckboxListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(s.nome),
                          value: marcado,
                          onChanged: (val) {
                            setDialogState(() {
                              if (val == true) {
                                servicosSelecionados.add(idInt);
                              } else {
                                servicosSelecionados.remove(idInt);
                              }
                            });
                          },
                        );
                      }),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (servicosSelecionados.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Selecione pelo menos 1 serviço!'),
                      ),
                    );
                    return;
                  }

                  final vm = context.read<BarbeiroViewModel>();
                  final ok = await vm.cadastrarBarbeiro(
                    nome: nomeCtrl.text.trim(),
                    email: emailCtrl.text.trim(),
                    telefone: telCtrl.text.trim(),
                    senha: senhaCtrl.text,
                    servicos: servicosSelecionados.toList(),
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          ok
                              ? 'Barbeiro cadastrado!'
                              : (vm.erro ?? 'Erro ao cadastrar'),
                        ),
                      ),
                    );
                  }
                },
                child: const Text('Cadastrar'),
              ),
            ],
          );
        },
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
              InkWell(
                onTap: _selecionarData,
                child: Row(
                  children: [
                    const Icon(Icons.calendar_month, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Data: $dataFormatada',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_drop_down),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: _carregarDados,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Atualizar'),
              ),
            ],
          ),
        ),
        Expanded(
          child: vm.isLoading && vm.agendaDoDia.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : vm.erro != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(vm.erro!, textAlign: TextAlign.center),
                  ),
                )
              : vm.agendaDoDia.isEmpty
              ? const Center(child: Text('Nenhum agendamento para esta data.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: vm.agendaDoDia.length,
                  itemBuilder: (context, index) {
                    final item = vm.agendaDoDia[index];
                    final cliente =
                        item['nomeCliente'] ?? item['clienteNome'] ?? 'Cliente';

                    // Lê a lista de serviços (nomesServicos) com fallback
                    final nomesServicosRaw = item['nomesServicos'];
                    final servico =
                        (nomesServicosRaw is List && nomesServicosRaw.isNotEmpty)
                            ? nomesServicosRaw.join(', ')
                            : (item['nomeServico'] ??
                                    item['servicoNome'] ??
                                    'Serviço')
                                .toString();

                    final horarioRaw =
                        (item['horario'] ?? item['dataHora'] ?? '').toString();
                    final horario = horarioRaw.length >= 5
                        ? horarioRaw.substring(0, 5)
                        : horarioRaw;
                    final status = (item['status'] ?? '').toString();

                    // Valor total e status do pagamento
                    final valorTotal =
                        double.tryParse(
                          (item['valorTotal'] ?? 0).toString(),
                        ) ??
                        0.0;
                    final statusPagamento =
                        (item['statusPagamento'] ?? '').toString().toUpperCase();
                    final isPago =
                        item['pago'] == true || statusPagamento == 'PAGO';

                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.schedule),
                        title: Text(
                          '$cliente • $servico',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              status.isNotEmpty
                                  ? '$horario • $status • R\$ ${valorTotal.toStringAsFixed(2)}'
                                  : '$horario • R\$ ${valorTotal.toStringAsFixed(2)}',
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isPago ? 'Pago' : 'Pagamento pendente',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isPago ? Colors.green : Colors.orange,
                              ),
                            ),
                          ],
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Detalhes do Agendamento'),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Cliente: $cliente'),
                                  const SizedBox(height: 6),
                                  Text('Serviços: $servico'),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Valor: R\$ ${valorTotal.toStringAsFixed(2)}',
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      const Text('Pagamento: '),
                                      Text(
                                        isPago ? 'Pago' : 'Pendente',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: isPago
                                              ? Colors.green
                                              : Colors.orange,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Data: ${item['data'] ?? dataFormatada}',
                                  ),
                                  const SizedBox(height: 6),
                                  Text('Horário: $horario'),
                                  if (status.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text('Status: $status'),
                                  ],
                                ],
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text('Fechar'),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildAbaEquipe() {
    final vm = context.watch<BarbeiroViewModel>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Equipe de Barbeiros',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: _abrirModalNovoBarbeiro,
                icon: const Icon(Icons.person_add),
                label: const Text('Novo Barbeiro'),
              ),
            ],
          ),
        ),
        Expanded(
          child: vm.isLoading && vm.barbeiros.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : vm.barbeiros.isEmpty
                  ? const Center(child: Text('Nenhum barbeiro cadastrado.'))
                  : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: vm.barbeiros.length,
                  itemBuilder: (itemCtx, index) {
                    final barbeiro = vm.barbeiros[index];
                    return Card(
                      child: ListTile(
                        title: Text(
                          barbeiro.nome,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (barbeiro.email != null &&
                                barbeiro.email!.isNotEmpty)
                              Text(barbeiro.email!),
                            if (barbeiro.telefone != null &&
                                barbeiro.telefone!.isNotEmpty)
                              Text(barbeiro.telefone!),
                            Text(
                              barbeiro.ativo ? 'Ativo na agenda' : 'Inativo',
                              style: TextStyle(
                                color: barbeiro.ativo
                                    ? Colors.green
                                    : Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Switch(
                              value: barbeiro.ativo,
                              onChanged: (valor) async {
                                final ok = await vm.alternarStatusBarbeiro(
                                  barbeiro.id,
                                  valor,
                                );
                                if (!mounted) return;
                                if (!ok && vm.erro != null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(vm.erro!)),
                                  );
                                }
                              },
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.redAccent,
                              ),
                              tooltip: 'Excluir barbeiro',
                              onPressed: () async {
                                final confirmar = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Excluir Barbeiro'),
                                    content: Text(
                                      'Deseja realmente excluir ${barbeiro.nome}?',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, false),
                                        child: const Text('Cancelar'),
                                      ),
                                      FilledButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, true),
                                        child: const Text('Excluir'),
                                      ),
                                    ],
                                  ),
                                );

                                if (confirmar != true) return;
                                final ok = await vm.excluirBarbeiro(
                                  barbeiro.id,
                                );
                                if (!mounted) return;

                                if (ok) {
                                  final authVm = context.read<AuthViewModel>();
                                  final mesmoId =
                                      authVm.usuarioLogado?.id.toString() ==
                                      barbeiro.id;
                                  final mesmoEmail =
                                      authVm.usuarioLogado?.email
                                          .toLowerCase() ==
                                      barbeiro.email?.toLowerCase();

                                  if (mesmoId || mesmoEmail) {
                                    await authVm.logout();
                                    if (!mounted) return;
                                    Navigator.pushNamedAndRemoveUntil(
                                      context,
                                      AppRoutes.login,
                                      (_) => false,
                                    );
                                    return;
                                  }
                                }

                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      ok
                                          ? 'Barbeiro excluído!'
                                          : (vm.erro ?? 'Erro ao excluir'),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final titulos = [
      'Agenda do Barbeiro',
      'Gestão de Catálogo',
      'Vendas de Produtos',
      'Equipe',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titulos[_indiceAtual]),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Meu Perfil',
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.perfilCliente);
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sair',
            onPressed: () async {
              await context.read<AuthViewModel>().logout();
              if (!context.mounted) return;
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.login,
                (_) => false,
              );
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _indiceAtual,
        children: [
          _buildAbaAgenda(),
          const GestaoCatalogoPage(),
          const VendasBarbeiroPage(),
          _buildAbaEquipe(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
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
            icon: Icon(Icons.point_of_sale),
            label: 'Vendas',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Equipe'),
        ],
      ),
    );
  }
}