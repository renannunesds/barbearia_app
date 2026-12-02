import '../models/pagamento.dart';
import '../services/pagamento_service.dart';

class PagamentoRepository {
  final PagamentoService _service;

  PagamentoRepository({PagamentoService? service})
      : _service = service ?? PagamentoService();

  Future<List<Pagamento>> listarPorCliente(int clienteId) {
    return _service.listarPorCliente(clienteId);
  }

  Future<Pagamento?> buscarPorAgendamento(int agendamentoId) {
    return _service.buscarPorAgendamento(agendamentoId);
  }

  Future<Pagamento> registrarPagamento(Pagamento pagamento) {
    return _service.registrarPagamento(pagamento);
  }
}