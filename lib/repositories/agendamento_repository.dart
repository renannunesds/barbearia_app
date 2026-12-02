import '../models/agendamento.dart';
import '../services/agendamento_service.dart';

class AgendamentoRepository {
  final AgendamentoService _service;

  AgendamentoRepository({AgendamentoService? service})
      : _service = service ?? AgendamentoService();

  Future<List<Agendamento>> listarPorCliente(int clienteId) async {
    final lista = await _service.listarPorCliente(clienteId);
    lista.sort((a, b) => b.dataHora.compareTo(a.dataHora));
    return lista;
  }

  Future<List<String>> buscarHorariosOcupados(
    String barbeiroId,
    DateTime data,
  ) {
    return _service.buscarHorariosOcupados(barbeiroId, data);
  }

  Future<Agendamento> criarAgendamento(Agendamento agendamento) {
    return _service.criarAgendamento(agendamento);
  }

  Future<Agendamento> cancelarAgendamento(int id) {
    return _service.cancelarAgendamento(id);
  }
}