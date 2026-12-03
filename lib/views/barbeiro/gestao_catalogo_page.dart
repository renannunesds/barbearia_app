import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/produto.dart';
import '../../models/servico.dart';
import '../../viewmodels/catalogo_viewmodel.dart';

class GestaoCatalogoPage extends StatefulWidget {
  const GestaoCatalogoPage({super.key});

  @override
  State<GestaoCatalogoPage> createState() => _GestaoCatalogoPageState();
}

class _GestaoCatalogoPageState extends State<GestaoCatalogoPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CatalogoViewModel>().carregarCatalogo();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _abrirFormServico(CatalogoViewModel vm, {Servico? servico}) {
    final nomeCtrl = TextEditingController(text: servico?.nome ?? '');
    final precoCtrl = TextEditingController(text: servico?.preco.toString() ?? '');
    final duracaoCtrl =
        TextEditingController(text: servico?.duracaoMinutos.toString() ?? '30');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(servico == null ? 'Novo Serviço' : 'Editar Serviço'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nomeCtrl, decoration: const InputDecoration(labelText: 'Nome')),
            TextField(
              controller: precoCtrl,
              decoration: const InputDecoration(labelText: 'Preço (R\$)'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: duracaoCtrl,
              decoration: const InputDecoration(labelText: 'Duração (min)'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () async {
              final novo = Servico(
                id: servico?.id ?? '',
                nome: nomeCtrl.text.trim(),
                preco: double.tryParse(precoCtrl.text.replaceAll(',', '.')) ?? 0.0,
                duracaoMinutos: int.tryParse(duracaoCtrl.text) ?? 30,
              );
              final ok = await vm.salvarServico(novo);
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(ok
                        ? 'Serviço salvo com sucesso!'
                        : (vm.erro ?? 'Erro ao salvar serviço.')),
                  ),
                );
              }
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  void _abrirFormProduto(CatalogoViewModel vm, {Produto? produto}) {
    final nomeCtrl = TextEditingController(text: produto?.nome ?? '');
    final precoCtrl = TextEditingController(text: produto?.preco.toString() ?? '');
    final estoqueCtrl = TextEditingController(text: produto?.estoque.toString() ?? '0');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(produto == null ? 'Novo Produto' : 'Editar Produto'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nomeCtrl, decoration: const InputDecoration(labelText: 'Nome')),
            TextField(
              controller: precoCtrl,
              decoration: const InputDecoration(labelText: 'Preço (R\$)'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: estoqueCtrl,
              decoration: const InputDecoration(labelText: 'Estoque'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () async {
              final novo = Produto(
                id: produto?.id ?? '',
                nome: nomeCtrl.text.trim(),
                preco: double.tryParse(precoCtrl.text.replaceAll(',', '.')) ?? 0.0,
                estoque: int.tryParse(estoqueCtrl.text) ?? 0,
              );
              final ok = await vm.salvarProduto(novo);
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(ok
                        ? 'Produto salvo com sucesso!'
                        : (vm.erro ?? 'Erro ao salvar produto.')),
                  ),
                );
              }
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CatalogoViewModel>();

    return Scaffold(
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(icon: Icon(Icons.content_cut), text: 'Serviços'),
              Tab(icon: Icon(Icons.shopping_bag), text: 'Produtos'),
            ],
          ),
          Expanded(
            child: vm.isLoading
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    controller: _tabController,
                    children: [
                      // Aba Serviços
                      RefreshIndicator(
                        onRefresh: () => vm.carregarCatalogo(forceRefresh: true),
                        child: vm.servicos.isEmpty
                            ? ListView(
                                children: const [
                                  SizedBox(height: 120),
                                  Center(child: Text('Nenhum serviço cadastrado.')),
                                ],
                              )
                            : ListView.builder(
                                itemCount: vm.servicos.length,
                                itemBuilder: (_, i) {
                                  final s = vm.servicos[i];
                                  return ListTile(
                                    title: Text(s.nome),
                                    subtitle: Text(
                                        'R\$ ${s.preco.toStringAsFixed(2)} • ${s.duracaoMinutos} min'),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.edit),
                                          onPressed: () =>
                                              _abrirFormServico(vm, servico: s),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline),
                                          onPressed: () => vm.removerServico(s.id),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ),
                      // Aba Produtos
                      RefreshIndicator(
                        onRefresh: () => vm.carregarCatalogo(forceRefresh: true),
                        child: vm.produtos.isEmpty
                            ? ListView(
                                children: const [
                                  SizedBox(height: 120),
                                  Center(child: Text('Nenhum produto cadastrado.')),
                                ],
                              )
                            : ListView.builder(
                                itemCount: vm.produtos.length,
                                itemBuilder: (_, i) {
                                  final p = vm.produtos[i];
                                  return ListTile(
                                    title: Text(p.nome),
                                    subtitle: Text(
                                        'R\$ ${p.preco.toStringAsFixed(2)} • Estoque: ${p.estoque}'),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.edit),
                                          onPressed: () =>
                                              _abrirFormProduto(vm, produto: p),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline),
                                          onPressed: () => vm.removerProduto(p.id),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (_tabController.index == 0) {
            _abrirFormServico(vm);
          } else {
            _abrirFormProduto(vm);
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}