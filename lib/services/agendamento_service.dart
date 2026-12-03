import '../core/api_client.dart';
import '../models/agendamento.dart';

class AgendamentoService {
  final ApiClient _apiClient;

  // Ajuste aqui caso o controller Spring Boot utilize '/api/agendamentos'
  static const String _endpoint = '/agendamentos';

  AgendamentoService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<List<Agendamento>> listarTodos() async {
    final response = await _apiClient.get('$_endpoint?size=100');
    if (response.statusCode == 200) {
      final lista = ApiClient.extractHateoasList(response.body);
      return lista
          .map((item) => Agendamento.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Erro ao buscar agendamentos (HTTP ${response.statusCode}).');
  }

  Future<List<Agendamento>> listarPorCliente(
    int clienteId, {
    String? clienteNome,
  }) async {
    final response = await _apiClient.get('$_endpoint/cliente/$clienteId');
    if (response.statusCode == 200) {
      final lista = ApiClient.extractHateoasList(response.body);
      return lista
          .map((item) => Agendamento.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    // Fallback: caso o backend exponha apenas GET /agendamentos
    if (response.statusCode == 404) {
      final todos = await listarTodos();
      return todos.where((a) {
        if (a.clienteId != 0) return a.clienteId == clienteId;
        if (clienteNome != null && a.clienteNome != null) {
          return a.clienteNome!.trim().toLowerCase() ==
              clienteNome.trim().toLowerCase();
        }
        return false;
      }).toList();
    }

    throw Exception(
      'Erro ao carregar histórico de agendamentos (HTTP ${response.statusCode}).',
    );
  }

  Future<List<String>> buscarHorariosOcupados(
    String barbeiroId,
    DateTime data, {
    String? barbeiroNome,
  }) async {
    final todos = await listarTodos();
    final idAlvo = barbeiroId.trim();
    final nomeAlvo = barbeiroNome?.trim().toLowerCase();

    return todos
        .where((a) {
          final mesmoId = a.barbeiroId.trim() == idAlvo;
          final mesmoNome = nomeAlvo != null &&
              nomeAlvo.isNotEmpty &&
              (a.barbeiroNome?.trim().toLowerCase() == nomeAlvo);

          final naoCancelado = a.status.trim().toUpperCase() != 'CANCELADO';
          final mesmaData = a.dataHora.year == data.year &&
              a.dataHora.month == data.month &&
              a.dataHora.day == data.day;

          return (mesmoId || mesmoNome) && naoCancelado && mesmaData;
        })
        .map((a) => a.horarioFormatado)
        .toList();
  }

  Future<Agendamento> criarAgendamento(Agendamento agendamento) async {
    final response = await _apiClient.post(_endpoint, agendamento.toJson());
    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = ApiClient.decodeObject(response.body);
      return Agendamento.fromJson(data);
    }
    if (response.statusCode == 400 || response.statusCode == 409) {
      throw Exception('Este horário já está ocupado para o barbeiro selecionado.');
    }
    throw Exception('Não foi possível criar o agendamento (HTTP ${response.statusCode}).');
  }

  Future<void> cancelarAgendamento(int id) async {
    final response = await _apiClient.delete('$_endpoint/$id');

    if (response.statusCode == 200 || response.statusCode == 204) {
      return;
    }
    throw Exception('Erro ao cancelar agendamento (HTTP ${response.statusCode}).');
  }
}