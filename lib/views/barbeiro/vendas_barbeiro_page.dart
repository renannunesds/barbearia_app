import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/produto.dart';
import '../../viewmodels/catalogo_viewmodel.dart';
import '../../viewmodels/venda_viewmodel.dart';

class VendasBarbeiroPage extends StatefulWidget {
  const VendasBarbeiroPage({super.key});

  @override
  State<VendasBarbeiroPage> createState() => _VendasBarbeiroPageState();
}

class _VendasBarbeiroPageState extends State<VendasBarbeiroPage> {
  Produto? _produtoSelecionado;
  final TextEditingController _quantidadeController =
      TextEditingController(text: '1');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CatalogoViewModel>().carregarCatalogo();
      context.read<VendaViewModel>().carregarVendas();
    });
  }

  @override
  void dispose() {
    _quantidadeController.dispose();
    super.dispose();
  }

  int get _quantidade => int.tryParse(_quantidadeController.text) ?? 0;

  double get _subtotal {
    if (_produtoSelecionado == null || _quantidade <= 0) return 0.0;
    return _produtoSelecionado!.preco * _quantidade;
  }

  Future<void> _registrarVenda() async {
    if (_produtoSelecionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione um produto.')),
      );
      return;
    }

    if (_quantidade <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe uma quantidade válida.')),
      );
      return;
    }

    final idItem = int.tryParse(_produtoSelecionado!.id.toString());
    if (idItem == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ID do produto inválido.')),
      );
      return;
    }

    final vendaVm = context.read<VendaViewModel>();
    final catalogoVm = context.read<CatalogoViewModel>();

    final sucesso = await vendaVm.registrarVenda(idItem, _quantidade);

    if (!mounted) return;

    if (sucesso) {
      final produtoVendido = _produtoSelecionado!;
      final novoEstoque =
          (produtoVendido.estoque - _quantidade).clamp(0, 999999);

      // Limpa a seleção ANTES de recarregar a lista para não dar conflito no Dropdown
      setState(() {
        _produtoSelecionado = null;
        _quantidadeController.text = '1';
      });

      await catalogoVm.salvarProduto(
        produtoVendido.copyWith(estoque: novoEstoque),
      );
      await catalogoVm.carregarCatalogo(forceRefresh: true);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Venda registrada e estoque atualizado!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalogoVm = context.watch<CatalogoViewModel>();
    final vendaVm = context.watch<VendaViewModel>();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Formulário rápido de venda
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Nova Venda (Balcão)',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<Produto>(
                    value: _produtoSelecionado,
                    decoration: const InputDecoration(
                      labelText: 'Produto',
                      border: OutlineInputBorder(),
                    ),
                    items: catalogoVm.produtos.map((produto) {
                      return DropdownMenuItem<Produto>(
                        value: produto,
                        child: Text(
                          '${produto.nome} - R\$ ${produto.preco.toStringAsFixed(2)} (Est: ${produto.estoque})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (valor) {
                      setState(() {
                        _produtoSelecionado = valor;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _quantidadeController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Quantidade',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Subtotal: R\$ ${_subtotal.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: vendaVm.carregando ? null : _registrarVenda,
                    icon: const Icon(Icons.point_of_sale),
                    label: vendaVm.carregando
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Registrar Venda'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Histórico de Vendas',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: vendaVm.carregando && vendaVm.vendas.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : vendaVm.vendas.isEmpty
                    ? const Center(
                        child: Text('Nenhuma venda registrada ainda.'),
                      )
                    : ListView.builder(
                        itemCount: vendaVm.vendas.length,
                        itemBuilder: (context, index) {
                          final venda = vendaVm.vendas[index];
                          return Card(
                            child: ListTile(
                              leading: const Icon(Icons.shopping_bag),
                              title: Text(
                                venda.nomeItem ?? 'Item #${venda.idItem}',
                              ),
                              subtitle: Text(
                                'Qtd: ${venda.quantidade}'
                                '${venda.subtotal != null ? ' • Subtotal: R\$ ${venda.subtotal!.toStringAsFixed(2)}' : ''}',
                              ),
                              trailing: venda.id != null
                                  ? IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.red,
                                      ),
                                      onPressed: () =>
                                          vendaVm.excluirVenda(venda.id!),
                                    )
                                  : null,
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}