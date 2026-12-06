import 'package:flutter/material.dart';
import '../models/item_venda.dart';
import '../models/produto.dart';
import '../repositories/catalogo_repository.dart';
import '../repositories/venda_repository.dart';

class VendaViewModel extends ChangeNotifier {
  final VendaRepository _vendaRepository;
  final CatalogoRepository _catalogoRepository;

  VendaViewModel(this._vendaRepository, this._catalogoRepository);

  List<ItemVenda> vendas = [];
  bool carregando = false;
  String? erro;

  Future<void> carregarVendas() async {
    carregando = true;
    erro = null;
    notifyListeners();

    try {
      vendas = await _vendaRepository.listar();
    } catch (e) {
      erro = e.toString();
    } finally {
      carregando = false;
      notifyListeners();
    }
  }

  /// Registra a venda e baixa o estoque do produto vendido.
  /// Retorna true somente se a venda foi registrada E o estoque foi atualizado.
  Future<bool> registrarVenda(Produto produto, int quantidade) async {
    final idItem = int.tryParse(produto.id);
    if (idItem == null) {
      erro = 'ID do produto inválido.';
      notifyListeners();
      return false;
    }

    carregando = true;
    erro = null;
    notifyListeners();

    try {
      await _vendaRepository.registrar(idItem, quantidade);
    } catch (e) {
      erro = e.toString();
      carregando = false;
      notifyListeners();
      return false;
    }

    // Regra de negócio: a venda baixa o estoque do produto.
    String? erroEstoque;
    try {
      final novoEstoque = (produto.estoque - quantidade).clamp(0, 999999);
      await _catalogoRepository.salvarProduto(
        produto.copyWith(estoque: novoEstoque),
      );
    } catch (e) {
      erroEstoque =
          'Venda registrada, mas não foi possível atualizar o estoque: $e';
    }

    await carregarVendas();

    if (erroEstoque != null) {
      erro = erroEstoque;
      notifyListeners();
      return false;
    }
    return true;
  }

  Future<void> excluirVenda(int id) async {
    try {
      await _vendaRepository.excluir(id);
      await carregarVendas();
    } catch (e) {
      erro = e.toString();
      notifyListeners();
    }
  }
}
