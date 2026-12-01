import 'package:flutter/material.dart';
import '../models/produto.dart';
import '../models/servico.dart';
import '../repositories/catalogo_repository.dart';

class CatalogoViewModel extends ChangeNotifier {
  final CatalogoRepository _repository;

  CatalogoViewModel({CatalogoRepository? repository})
      : _repository = repository ?? CatalogoRepository();

  List<Servico> servicos = [];
  List<Produto> produtos = [];

  bool isLoading = false;
  String? erro;

  Future<void> carregarCatalogo({bool forceRefresh = false}) async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.listarServicos(forceRefresh: forceRefresh),
        _repository.listarProdutos(forceRefresh: forceRefresh),
      ]);
      servicos = results[0] as List<Servico>;
      produtos = results[1] as List<Produto>;
    } catch (e) {
      erro = 'Erro ao carregar catálogo: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> salvarServico(Servico servico) async {
    try {
      await _repository.salvarServico(servico);
      servicos = await _repository.listarServicos(forceRefresh: true);
      notifyListeners();
      return true;
    } catch (e) {
      erro = 'Erro ao salvar serviço: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> removerServico(String id) async {
    try {
      await _repository.removerServico(id);
      servicos.removeWhere((s) => s.id == id);
      notifyListeners();
    } catch (e) {
      erro = 'Erro ao remover serviço: $e';
      notifyListeners();
    }
  }

  Future<bool> salvarProduto(Produto produto) async {
    try {
      await _repository.salvarProduto(produto);
      produtos = await _repository.listarProdutos(forceRefresh: true);
      notifyListeners();
      return true;
    } catch (e) {
      erro = 'Erro ao salvar produto: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> removerProduto(String id) async {
    try {
      await _repository.removerProduto(id);
      produtos.removeWhere((p) => p.id == id);
      notifyListeners();
    } catch (e) {
      erro = 'Erro ao remover produto: $e';
      notifyListeners();
    }
  }
}