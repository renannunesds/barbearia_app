import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_routes.dart';
import '../../models/barbeiro.dart';
import '../../models/servico.dart';
import '../../viewmodels/agendamento_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/barbeiro_viewmodel.dart';
import '../../viewmodels/catalogo_viewmodel.dart';

class NovoAgendamentoPage extends StatefulWidget {
  const NovoAgendamentoPage({super.key});

  @override
  State<NovoAgendamentoPage> createState() => _NovoAgendamentoPageState();
}

class _NovoAgendamentoPageState extends State<NovoAgendamentoPage> {
  final _formKey = GlobalKey<FormState>();
  final _observacoesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AgendamentoViewModel>().limparSelecao();
      context.read<BarbeiroViewModel>().carregarBarbeiros(forceRefresh: true);
      context.read<CatalogoViewModel>().carregarCatalogo(forceRefresh: true);
    });
  }

  @override
  void dispose() {
    _observacoesController.dispose();
    super.dispose();
  }

  Future<void> _escolherData(AgendamentoViewModel agendamentoVm) async {
    final hoje = DateTime.now();
    var dataInicial = agendamentoVm.dataSelecionada;

    // Garante que o initialDate nunca seja domingo para evitar erro no showDatePicker
    if (dataInicial.weekday == DateTime.sunday) {
      dataInicial = dataInicial.add(const Duration(days: 1));
    }

    final selecionada = await showDatePicker(
      context: context,
      initialDate: dataInicial,
      firstDate: DateTime(hoje.year, hoje.month, hoje.day),
      lastDate: hoje.add(const Duration(days: 60)),
      selectableDayPredicate: (data) => data.weekday != DateTime.sunday,
    );

    if (selecionada != null) {
      await agendamentoVm.selecionarData(selecionada);
    }
  }

  String _formatarData(DateTime data) {
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    return '$dia/$mes/${data.year}';
  }

  Future<void> _confirmar() async {
    final agendamentoVm = context.read<AgendamentoViewModel>();
    final usuario = context.read<AuthViewModel>().usuarioLogado;

    if (usuario == null || usuario.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sessão inválida. Faça login novamente para agendar.'),
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    if (agendamentoVm.servicosSelecionados.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecione pelo menos um serviço para continuar.'),
        ),
      );
      return;
    }

    if (agendamentoVm.horarioSelecionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecione um horário disponível para continuar.'),
        ),
      );
      return;
    }

    final criado = await agendamentoVm.confirmarAgendamento(
      clienteId: usuario.id!,
      clienteNome: usuario.nome,
      observacoes: _observacoesController.text,
    );

    if (!mounted) return;

    if (criado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            agendamentoVm.erro ?? 'Não foi possível concluir o agendamento.',
          ),
        ),
      );
      return;
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
        title: const Text('Agendamento Confirmado!'),
        content: Text(
          'Seu horário para ${criado.servicoNome ?? 'o serviço'} com '
          '${criado.barbeiroNome ?? 'o barbeiro'} foi marcado para '
          '${criado.dataFormatada} às ${criado.horarioFormatado}.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pushReplacementNamed(
                context,
                AppRoutes.historicoCliente,
              );
            },
            child: const Text('Ver Meus Agendamentos'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pushReplacementNamed(
                context,
                AppRoutes.pagamentoCliente,
                arguments: criado,
              );
            },
            child: const Text('Pagar Agora'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final agendamentoVm = context.watch<AgendamentoViewModel>();
    final barbeiroVm = context.watch<BarbeiroViewModel>();
    final catalogoVm = context.watch<CatalogoViewModel>();

    final barbeirosAtivos =
        barbeiroVm.barbeiros.where((b) => b.ativo).toList();
    final servicosDisponiveis = catalogoVm.servicos;
    final carregandoDados = barbeiroVm.isLoading || catalogoVm.isLoading;

    final barbeiroSelecionado = agendamentoVm.barbeiroSelecionado;
    final servicosDoBarbeiro = barbeiroSelecionado == null
        ? <Servico>[]
        : servicosDisponiveis.where((s) {
            if (barbeiroSelecionado.servicos.isNotEmpty) {
              return barbeiroSelecionado.servicos.any(
                (nome) =>
                    nome.trim().toLowerCase() == s.nome.trim().toLowerCase(),
              );
            }
            if (s.barbeiroId == null && s.barbeiroNome == null) {
              return true;
            }
            final bateId =
                s.barbeiroId != null && s.barbeiroId == barbeiroSelecionado.id;
            final bateNome = s.barbeiroNome != null &&
                s.barbeiroNome!.trim().toLowerCase() ==
                    barbeiroSelecionado.nome.trim().toLowerCase();
            return bateId || bateNome;
          }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Novo Agendamento'),
      ),
      body: carregandoDados
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (barbeiroVm.erro != null || catalogoVm.erro != null)
                      Card(
                        color: Theme.of(context).colorScheme.errorContainer,
                        margin: const EdgeInsets.only(bottom: 16),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              const Icon(Icons.warning_amber_rounded),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  barbeiroVm.erro ?? catalogoVm.erro ?? '',
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.refresh),
                                onPressed: () {
                                  barbeiroVm.carregarBarbeiros(
                                    forceRefresh: true,
                                  );
                                  catalogoVm.carregarCatalogo(
                                    forceRefresh: true,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    const Text(
                      '1. Escolha o Barbeiro',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      key: ValueKey(
                          'barbeiro_${agendamentoVm.barbeiroSelecionado?.id}'),
                      initialValue: agendamentoVm.barbeiroSelecionado?.id,
                      decoration: const InputDecoration(
                        labelText: 'Barbeiro',
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                      ),
                      items: barbeirosAtivos.map((Barbeiro barbeiro) {
                        final esp = barbeiro.especialidade;
                        final label = (esp != null && esp.isNotEmpty)
                            ? '${barbeiro.nome} ($esp)'
                            : barbeiro.nome;
                        return DropdownMenuItem<String>(
                          value: barbeiro.id,
                          child: Text(label),
                        );
                      }).toList(),
                      onChanged: (id) {
                        if (id == null) return;
                        final selecionado = barbeirosAtivos.firstWhere(
                          (b) => b.id == id,
                        );
                        agendamentoVm.selecionarBarbeiro(selecionado);
                      },
                      validator: (value) =>
                          value == null ? 'Selecione um barbeiro' : null,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      '2. Escolha os Serviços',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (barbeiroSelecionado == null)
                      const Text(
                        'Selecione um barbeiro acima para visualizar os serviços.',
                        style: TextStyle(color: Colors.grey),
                      )
                    else if (servicosDoBarbeiro.isEmpty)
                      const Text(
                        'Nenhum serviço vinculado a este barbeiro.',
                        style: TextStyle(color: Colors.redAccent),
                      )
                    else
                      Card(
                        margin: EdgeInsets.zero,
                        child: Column(
                          children: servicosDoBarbeiro.map((Servico servico) {
                            final marcado = agendamentoVm.servicosSelecionados
                                .any((s) => s.id == servico.id);
                            return CheckboxListTile(
                              value: marcado,
                              onChanged: (_) =>
                                  agendamentoVm.alternarServico(servico),
                              title: Text(servico.nome),
                              subtitle: Text(
                                'R\$ ${servico.preco.toStringAsFixed(2)} • ${servico.duracaoMinutos} min',
                              ),
                              controlAffinity: ListTileControlAffinity.leading,
                            );
                          }).toList(),
                        ),
                      ),
                    const SizedBox(height: 20),
                    const Text(
                      '3. Data e Horário',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_month),
                      label: Text(
                        'Data selecionada: ${_formatarData(agendamentoVm.dataSelecionada)}',
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => _escolherData(agendamentoVm),
                    ),
                    const SizedBox(height: 12),
                    if (agendamentoVm.barbeiroSelecionado == null)
                      const Text(
                        'Selecione um barbeiro acima para visualizar os horários livres.',
                        style: TextStyle(color: Colors.grey),
                      )
                    else if (agendamentoVm.isLoadingHorarios)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (agendamentoVm.horariosDisponiveis.isEmpty)
                      const Text(
                        'Nenhum horário disponível para esta data.',
                        style: TextStyle(color: Colors.redAccent),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: agendamentoVm.horariosDisponiveis.map((hora) {
                          final selecionado =
                              agendamentoVm.horarioSelecionado == hora;
                          return ChoiceChip(
                            label: Text(hora),
                            selected: selecionado,
                            onSelected: (_) =>
                                agendamentoVm.selecionarHorario(hora),
                          );
                        }).toList(),
                      ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _observacoesController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Observações (opcional)',
                        hintText: 'Ex.: Corte degradê, aparar barba...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (agendamentoVm.servicosSelecionados.isNotEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Resumo do Agendamento',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const Divider(),
                              Text(
                                'Barbeiro: ${agendamentoVm.barbeiroSelecionado?.nome ?? 'Não selecionado'}',
                              ),
                              Text(
                                'Serviços: ${agendamentoVm.servicosSelecionados.map((s) => s.nome).join(', ')}',
                              ),
                              Text(
                                'Data/Hora: ${_formatarData(agendamentoVm.dataSelecionada)}'
                                '${agendamentoVm.horarioSelecionado != null ? ' às ${agendamentoVm.horarioSelecionado}' : ''}',
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Total: R\$ ${agendamentoVm.valorTotalSelecionado.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      icon: agendamentoVm.isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.check),
                      label: Text(
                        agendamentoVm.isLoading
                            ? 'Confirmando...'
                            : 'Confirmar Agendamento',
                      ),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: agendamentoVm.isLoading ? null : _confirmar,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}