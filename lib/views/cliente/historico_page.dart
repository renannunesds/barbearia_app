import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_routes.dart';
import '../../models/agendamento.dart';
import '../../viewmodels/agendamento_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/catalogo_viewmodel.dart';
import '../../viewmodels/pagamento_viewmodel.dart';

class HistoricoPage extends StatefulWidget {
  const HistoricoPage({super.key});

  @override
  State<HistoricoPage> createState() => _HistoricoPageState();
}

class _HistoricoPageState extends State<HistoricoPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _carregarDados();
    });
  }

  Future<void> _carregarDados() async {
    if (!mounted) return;
    final usuario = context.read<AuthViewModel>().usuarioLogado;
    if (usuario?.id == null) return;

    final agendamentoVm = context.read<AgendamentoViewModel>();
    final pagamentoVm = context.read<PagamentoViewModel>();
    final catalogoVm = context.read<CatalogoViewModel>();

    await Future.wait([
      agendamentoVm.carregarAgendamentosCliente(
        usuario!.id!,
        clienteNome: usuario.nome,
      ),
      pagamentoVm.carregarPagamentosCliente(usuario.id!),
      if (catalogoVm.servicos.isEmpty) catalogoVm.carregarCatalogo(),
    ]);

    if (!mounted) return;
    agendamentoVm.sincronizarPagamentos(pagamentoVm.pagamentos);
  }

  Future<void> _confirmarCancelamento(Agendamento agendamento) async {
    if (agendamento.id == null) return;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancelar Agendamento'),
        content: Text(
          'Deseja realmente cancelar o agendamento de '
          '${agendamento.servicoNome ?? 'serviço'} no dia '
          '${agendamento.dataFormatada} às ${agendamento.horarioFormatado}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Voltar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirmar Cancelamento'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    final agendamentoVm = context.read<AgendamentoViewModel>();
    final sucesso = await agendamentoVm.cancelarAgendamento(agendamento.id!);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sucesso
              ? 'Agendamento cancelado com sucesso.'
              : (agendamentoVm.erro ?? 'Erro ao cancelar agendamento.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<AuthViewModel>().usuarioLogado;
    final agendamentoVm = context.watch<AgendamentoViewModel>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Meus Agendamentos'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Atualizar',
              onPressed: _carregarDados,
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
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.event_available), text: 'Próximos'),
              Tab(icon: Icon(Icons.history), text: 'Histórico'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          icon: const Icon(Icons.add),
          label: const Text('Agendar'),
          onPressed: () async {
            await Navigator.pushNamed(context, AppRoutes.novoAgendamento);
            _carregarDados();
          },
        ),
        body: usuario?.id == null
            ? const Center(
                child: Text('Faça login para visualizar seus agendamentos.'),
              )
            : agendamentoVm.isLoading
                ? const Center(child: CircularProgressIndicator())
                : agendamentoVm.erro != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                agendamentoVm.erro!,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                icon: const Icon(Icons.refresh),
                                label: const Text('Tentar novamente'),
                                onPressed: _carregarDados,
                              ),
                            ],
                          ),
                        ),
                      )
                    : TabBarView(
                        children: [
                          _ListaAgendamentos(
                            itens: agendamentoVm.agendamentosAtivos,
                            mensagemVazia:
                                'Você não possui agendamentos futuros.',
                            onRefresh: _carregarDados,
                            onCancelar: _confirmarCancelamento,
                            onPagar: (ag) async {
                              await Navigator.pushNamed(
                                context,
                                AppRoutes.pagamentoCliente,
                                arguments: ag,
                              );
                              _carregarDados();
                            },
                          ),
                          _ListaAgendamentos(
                            itens: agendamentoVm.historicoFinalizado,
                            mensagemVazia:
                                'Nenhum atendimento concluído ou cancelado ainda.',
                            onRefresh: _carregarDados,
                            onCancelar: _confirmarCancelamento,
                            onPagar: (ag) async {
                              await Navigator.pushNamed(
                                context,
                                AppRoutes.pagamentoCliente,
                                arguments: ag,
                              );
                              _carregarDados();
                            },
                          ),
                        ],
                      ),
      ),
    );
  }
}

class _ListaAgendamentos extends StatelessWidget {
  final List<Agendamento> itens;
  final String mensagemVazia;
  final Future<void> Function() onRefresh;
  final void Function(Agendamento) onCancelar;
  final void Function(Agendamento) onPagar;

  const _ListaAgendamentos({
    required this.itens,
    required this.mensagemVazia,
    required this.onRefresh,
    required this.onCancelar,
    required this.onPagar,
  });

  Color _corStatus(String status) {
    switch (status.toUpperCase()) {
      case 'CONFIRMADO':
        return Colors.blue;
      case 'CONCLUIDO':
        return Colors.green;
      case 'CANCELADO':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  double _obterValorReal(Agendamento agendamento, CatalogoViewModel catalogoVm) {
    if (agendamento.valorTotal > 0) return agendamento.valorTotal;

    for (final servico in catalogoVm.servicos) {
      final mesmoId = servico.id.toString() == agendamento.servicoId;
      final mesmoNome = agendamento.servicoNome != null &&
          servico.nome.trim().toLowerCase() ==
              agendamento.servicoNome!.trim().toLowerCase();
      if (mesmoId || mesmoNome) {
        return servico.preco;
      }
    }
    return 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final catalogoVm = context.watch<CatalogoViewModel>();

    if (itens.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          children: [
            const SizedBox(height: 120),
            Icon(Icons.event_busy, size: 56, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Center(
              child: Text(
                mensagemVazia,
                style: const TextStyle(fontSize: 15, color: Colors.grey),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        itemCount: itens.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = itens[index];
          final corStatus = _corStatus(item.status);
          final valorReal = _obterValorReal(item, catalogoVm);

          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.servicoNome ?? 'Serviço #${item.servicoId}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Chip(
                        label: Text(
                          item.status,
                          style: TextStyle(
                            color: corStatus,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        side: BorderSide(color: corStatus),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.person, size: 16, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text(
                        'Barbeiro: ${item.barbeiroNome ?? '#${item.barbeiroId}'}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.access_time, size: 16, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text('${item.dataFormatada} às ${item.horarioFormatado}'),
                    ],
                  ),
                  if (item.observacoes != null &&
                      item.observacoes!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Obs.: ${item.observacoes}',
                      style: const TextStyle(
                        fontStyle: FontStyle.italic,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'R\$ ${valorReal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: [
                          Icon(
                            item.pago ? Icons.verified : Icons.pending_actions,
                            size: 18,
                            color: item.pago ? Colors.green : Colors.orange,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            item.pago ? 'Pago' : 'Pagamento pendente',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: item.pago ? Colors.green : Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (item.podeCancelar || item.podePagar) ...[
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (item.podeCancelar)
                          OutlinedButton.icon(
                            icon: const Icon(Icons.cancel_outlined, size: 18),
                            label: const Text('Cancelar'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                            ),
                            onPressed: () => onCancelar(item),
                          ),
                        if (item.podeCancelar && item.podePagar)
                          const SizedBox(width: 8),
                        if (item.podePagar)
                          FilledButton.icon(
                            icon: const Icon(Icons.payments_outlined, size: 18),
                            label: const Text('Pagar'),
                            onPressed: () => onPagar(item),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}