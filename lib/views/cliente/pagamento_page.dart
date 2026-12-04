import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/app_routes.dart';
import '../../models/agendamento.dart';
import '../../viewmodels/agendamento_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/catalogo_viewmodel.dart';
import '../../viewmodels/pagamento_viewmodel.dart';

class PagamentoPage extends StatefulWidget {
  const PagamentoPage({super.key});

  @override
  State<PagamentoPage> createState() => _PagamentoPageState();
}

class _PagamentoPageState extends State<PagamentoPage> {
  final _cartaoFormKey = GlobalKey<FormState>();
  final _numeroCartaoController = TextEditingController();
  final _nomeCartaoController = TextEditingController();
  final _validadeController = TextEditingController();
  final _cvvController = TextEditingController();

  Agendamento? _agendamentoSelecionado;
  bool _argumentoCarregado = false;

  static const String _codigoPixSimulado =
      '00020126580014BR.GOV.BCB.PIX0136barbearia-app-pagamento-instantaneo5204000053039865802BR5913BARBEARIA APP6009GOIANIA62070503***6304ABCD';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_argumentoCarregado) {
      _argumentoCarregado = true;
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Agendamento) {
        _agendamentoSelecionado = args;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<PagamentoViewModel>().limparEstado();

        final catalogoVm = context.read<CatalogoViewModel>();
        if (catalogoVm.servicos.isEmpty) {
          catalogoVm.carregarCatalogo();
        }

        final usuario = context.read<AuthViewModel>().usuarioLogado;
        if (_agendamentoSelecionado == null && usuario?.id != null) {
          context.read<AgendamentoViewModel>().carregarAgendamentosCliente(
                usuario!.id!,
                clienteNome: usuario.nome,
              );
        }
      });
    }
  }

  @override
  void dispose() {
    _numeroCartaoController.dispose();
    _nomeCartaoController.dispose();
    _validadeController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  bool _isCartao(String metodo) =>
      metodo == 'CARTAO_CREDITO' || metodo == 'CARTAO_DEBITO';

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

  Future<void> _finalizarPagamento() async {
    final usuario = context.read<AuthViewModel>().usuarioLogado;
    final pagamentoVm = context.read<PagamentoViewModel>();
    final agendamentoVm = context.read<AgendamentoViewModel>();
    final catalogoVm = context.read<CatalogoViewModel>();

    if (usuario?.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Usuário não autenticado.')),
      );
      return;
    }

    if (_agendamentoSelecionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecione um agendamento pendente para pagar.'),
        ),
      );
      return;
    }

    if (_isCartao(pagamentoVm.metodoSelecionado)) {
      if (!_cartaoFormKey.currentState!.validate()) return;
    }

    final valorReal = _obterValorReal(_agendamentoSelecionado!, catalogoVm);
    final agendamentoComValor =
        _agendamentoSelecionado!.copyWith(valorTotal: valorReal);

    final comprovante = await pagamentoVm.processarPagamento(
      agendamento: agendamentoComValor,
      clienteId: usuario!.id!,
    );

    if (!mounted) return;

    if (comprovante == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            pagamentoVm.erro ?? 'Erro ao processar pagamento.',
          ),
        ),
      );
      return;
    }

    final isDinheiro = pagamentoVm.metodoSelecionado == 'DINHEIRO';

    if (_agendamentoSelecionado!.id != null && !isDinheiro) {
      agendamentoVm.marcarComoPago(_agendamentoSelecionado!.id!);
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          isDinheiro ? Icons.schedule : Icons.verified,
          color: isDinheiro ? Colors.orange : Colors.green,
          size: 48,
        ),
        title: Text(
          isDinheiro ? 'Agendamento Confirmado!' : 'Pagamento Realizado!',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Serviço: ${_agendamentoSelecionado!.servicoNome ?? 'Agendamento #${_agendamentoSelecionado!.id}'}',
            ),
            Text('Forma: ${comprovante.metodoLabel}'),
            Text(
              isDinheiro
                  ? 'Valor a pagar na barbearia: R\$ ${comprovante.valor.toStringAsFixed(2)}'
                  : 'Valor pago: R\$ ${comprovante.valor.toStringAsFixed(2)}',
            ),
            Text('Data: ${comprovante.dataFormatada}'),
            if (comprovante.codigoTransacao != null)
              Text('Transação: ${comprovante.codigoTransacao}'),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.historicoCliente,
                ModalRoute.withName(AppRoutes.homeCliente),
              );
            },
            child: const Text('Concluir'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pagamentoVm = context.watch<PagamentoViewModel>();
    final agendamentoVm = context.watch<AgendamentoViewModel>();
    final catalogoVm = context.watch<CatalogoViewModel>();

    final pendentes =
        agendamentoVm.agendamentos.where((a) => a.podePagar).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pagamento'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_agendamentoSelecionado == null) ...[
              const Text(
                'Selecione um agendamento pendente',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (agendamentoVm.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (pendentes.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Text(
                          'Nenhum agendamento com pagamento pendente.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () => Navigator.pushReplacementNamed(
                            context,
                            AppRoutes.novoAgendamento,
                          ),
                          child: const Text('Fazer Novo Agendamento'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                DropdownButtonFormField<int>(
                  decoration: const InputDecoration(
                    labelText: 'Agendamento',
                    border: OutlineInputBorder(),
                  ),
                  items: pendentes.map((ag) {
                    final valorItem = _obterValorReal(ag, catalogoVm);
                    return DropdownMenuItem<int>(
                      value: ag.id,
                      child: Text(
                        '${ag.servicoNome ?? 'Serviço'} - ${ag.dataFormatada} (R\$ ${valorItem.toStringAsFixed(2)})',
                      ),
                    );
                  }).toList(),
                  onChanged: (id) {
                    if (id == null) return;
                    setState(() {
                      _agendamentoSelecionado =
                          pendentes.firstWhere((a) => a.id == id);
                    });
                  },
                ),
            ],
            if (_agendamentoSelecionado != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Resumo da Cobrança',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Divider(),
                      Text(
                        'Serviço: ${_agendamentoSelecionado!.servicoNome ?? '#${_agendamentoSelecionado!.servicoId}'}',
                      ),
                      Text(
                        'Barbeiro: ${_agendamentoSelecionado!.barbeiroNome ?? '#${_agendamentoSelecionado!.barbeiroId}'}',
                      ),
                      Text(
                        'Data/Hora: ${_agendamentoSelecionado!.dataFormatada} às ${_agendamentoSelecionado!.horarioFormatado}',
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total a pagar:',
                            style: TextStyle(fontSize: 16),
                          ),
                          Text(
                            'R\$ ${_obterValorReal(_agendamentoSelecionado!, catalogoVm).toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Forma de Pagamento',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              _OpcaoMetodoPagamento(
                titulo: 'Pix',
                subtitulo: 'Aprovação imediata',
                icone: Icons.qr_code_2,
                selecionado: pagamentoVm.metodoSelecionado == 'PIX',
                onTap: () => pagamentoVm.selecionarMetodo('PIX'),
              ),
              const SizedBox(height: 8),
              _OpcaoMetodoPagamento(
                titulo: 'Cartão de Crédito',
                subtitulo: 'Pagamento à vista',
                icone: Icons.credit_card,
                selecionado: pagamentoVm.metodoSelecionado == 'CARTAO_CREDITO',
                onTap: () => pagamentoVm.selecionarMetodo('CARTAO_CREDITO'),
              ),
              const SizedBox(height: 8),
              _OpcaoMetodoPagamento(
                titulo: 'Cartão de Débito',
                subtitulo: 'Débito online',
                icone: Icons.credit_score,
                selecionado: pagamentoVm.metodoSelecionado == 'CARTAO_DEBITO',
                onTap: () => pagamentoVm.selecionarMetodo('CARTAO_DEBITO'),
              ),
              const SizedBox(height: 8),
              _OpcaoMetodoPagamento(
                titulo: 'Dinheiro no Local',
                subtitulo: 'Pagar diretamente na barbearia',
                icone: Icons.payments_outlined,
                selecionado: pagamentoVm.metodoSelecionado == 'DINHEIRO',
                onTap: () => pagamentoVm.selecionarMetodo('DINHEIRO'),
              ),
              const SizedBox(height: 16),
              if (pagamentoVm.metodoSelecionado == 'PIX')
                Card(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Código Pix Copia e Cola',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        const SelectableText(
                          _codigoPixSimulado,
                          maxLines: 2,
                          style: TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.copy, size: 18),
                          label: const Text('Copiar Código Pix'),
                          onPressed: () {
                            Clipboard.setData(
                              const ClipboardData(text: _codigoPixSimulado),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Código Pix copiado!'),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              if (_isCartao(pagamentoVm.metodoSelecionado))
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _cartaoFormKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _numeroCartaoController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Número do Cartão',
                              hintText: '0000 0000 0000 0000',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) {
                              final digits = (v ?? '').replaceAll(' ', '');
                              if (digits.length < 13) {
                                return 'Informe um número de cartão válido';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _nomeCartaoController,
                            textCapitalization: TextCapitalization.characters,
                            decoration: const InputDecoration(
                              labelText: 'Nome Impresso no Cartão',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) => (v == null || v.trim().length < 3)
                                ? 'Informe o nome do titular'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _validadeController,
                                  keyboardType: TextInputType.datetime,
                                  decoration: const InputDecoration(
                                    labelText: 'Validade (MM/AA)',
                                    border: OutlineInputBorder(),
                                  ),
                                  validator: (v) =>
                                      (v == null || v.trim().length < 4)
                                          ? 'Inválida'
                                          : null,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _cvvController,
                                  keyboardType: TextInputType.number,
                                  obscureText: true,
                                  decoration: const InputDecoration(
                                    labelText: 'CVV',
                                    border: OutlineInputBorder(),
                                  ),
                                  validator: (v) =>
                                      (v == null || v.trim().length < 3)
                                          ? 'Inválido'
                                          : null,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              FilledButton.icon(
                icon: pagamentoVm.isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.lock_outline),
                label: Text(
                  pagamentoVm.isLoading
                      ? 'Processando...'
                      : 'Confirmar Pagamento',
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: pagamentoVm.isLoading ? null : _finalizarPagamento,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OpcaoMetodoPagamento extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final IconData icone;
  final bool selecionado;
  final VoidCallback onTap;

  const _OpcaoMetodoPagamento({
    required this.titulo,
    required this.subtitulo,
    required this.icone,
    required this.selecionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selecionado ? colorScheme.primary : Colors.grey.shade400,
            width: selecionado ? 2 : 1,
          ),
          color: selecionado ? colorScheme.primaryContainer : null,
        ),
        child: Row(
          children: [
            Icon(
              icone,
              color: selecionado ? colorScheme.primary : Colors.grey.shade700,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    subtitulo,
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
            Icon(
              selecionado
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: selecionado ? colorScheme.primary : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}