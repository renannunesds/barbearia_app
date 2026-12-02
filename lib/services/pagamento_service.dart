import '../core/api_client.dart';
import '../models/pagamento.dart';

class PagamentoService {
  final ApiClient _apiClient;

  // Ajuste aqui caso o controller Spring Boot utilize '/api/pagamentos'
  static const String _endpoint = '/pagamentos';

  PagamentoService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<List<Pagamento>> listarTodos() async {
    final response = await _apiClient.get(_endpoint);
    if (response.statusCode == 200) {
      final lista = ApiClient.extractHateoasList(response.body);
      return lista
          .map((item) => Pagamento.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Erro ao buscar pagamentos (HTTP ${response.statusCode}).');
  }

  Future<List<Pagamento>> listarPorCliente(int clienteId) async {
    final response = await _apiClient.get('$_endpoint/cliente/$clienteId');
    if (response.statusCode == 200) {
      final lista = ApiClient.extractHateoasList(response.body);
      return lista
          .map((item) => Pagamento.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    if (response.statusCode == 404) {
      final todos = await listarTodos();
      return todos.where((p) => p.clienteId == clienteId).toList();
    }

    throw Exception(
      'Erro ao carregar pagamentos do cliente (HTTP ${response.statusCode}).',
    );
  }

  Future<Pagamento?> buscarPorAgendamento(int agendamentoId) async {
    final response =
        await _apiClient.get('$_endpoint/agendamento/$agendamentoId');
    if (response.statusCode == 200) {
      final data = ApiClient.decodeObject(response.body);
      return Pagamento.fromJson(data);
    }
    if (response.statusCode == 404) return null;

    throw Exception(
      'Erro ao consultar pagamento do agendamento (HTTP ${response.statusCode}).',
    );
  }

  Future<Pagamento> registrarPagamento(Pagamento pagamento) async {
    final response = await _apiClient.post(_endpoint, pagamento.toJson());
    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = ApiClient.decodeObject(response.body);
      return Pagamento.fromJson(data);
    }
    throw Exception(
      'Falha ao processar pagamento (HTTP ${response.statusCode}).',
    );
  }
}