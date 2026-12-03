import '../core/api_client.dart';
import '../models/pagamento.dart';

class PagamentoService {
  final ApiClient _apiClient;

  static const String _endpoint = '/pagamentos';

  PagamentoService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<List<Pagamento>> listarTodos() async {
    final response = await _apiClient.get(_endpoint);
    if (response.statusCode == 200) {
      final lista = ApiClient.extractHateoasList(response.body);
      return lista
          .map(
            (item) => Pagamento.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
    }
    throw Exception('Erro ao buscar pagamentos (HTTP ${response.statusCode}).');
  }

  Future<List<Pagamento>> listarPorCliente(int clienteId) async {
    final todos = await listarTodos();
    final filtrados = todos.where((p) => p.clienteId == clienteId).toList();
    return filtrados.isNotEmpty ? filtrados : todos;
  }

  Future<Pagamento> registrarPagamento(Pagamento pagamento) async {
    final response = await _apiClient.post(_endpoint, pagamento.toJson());
    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = ApiClient.decodeObject(response.body);
      return Pagamento.fromJson(data);
    }
    throw Exception(
      'Falha ao processar pagamento (HTTP ${response.statusCode}): ${response.body}',
    );
  }
}