import '../models/item_venda.dart';
import '../services/venda_service.dart';

class VendaRepository {
  final VendaService _service;

  VendaRepository(this._service);

  Future<List<ItemVenda>> listar() => _service.listarItensVenda();

  Future<ItemVenda> registrar(int idItem, int quantidade) =>
      _service.registrarVenda(idItem, quantidade);

  Future<void> excluir(int id) => _service.excluirVenda(id);
}