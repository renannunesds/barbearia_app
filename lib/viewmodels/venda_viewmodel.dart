import 'package:flutter/material.dart';
import '../models/item_venda.dart';
import '../repositories/venda_repository.dart';

class VendaViewModel extends ChangeNotifier {
  final VendaRepository _repository;

  VendaViewModel(this._repository);

  List<ItemVenda> vendas = [];
  bool carregando = false;
  String? erro;

  Future<void> carregarVendas() async {
    carregando = true;
    erro = null;
    notifyListeners();

    try {
      vendas = await _repository.listar();
    } catch (e) {
      erro = e.toString();
    } finally {
      carregando = false;
      notifyListeners();
    }
  }

  Future<bool> registrarVenda(int idItem, int quantidade) async {
    carregando = true;
    erro = null;
    notifyListeners();

    try {
      await _repository.registrar(idItem, quantidade);
      await carregarVendas();
      return true;
    } catch (e) {
      erro = e.toString();
      carregando = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> excluirVenda(int id) async {
    try {
      await _repository.excluir(id);
      await carregarVendas();
    } catch (e) {
      erro = e.toString();
      notifyListeners();
    }
  }
}