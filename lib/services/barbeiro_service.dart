import '../core/api_client.dart';
import '../models/barbeiro.dart';

class BarbeiroService {
  final ApiClient _apiClient;

  BarbeiroService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<List<Barbeiro>> listarBarbeiros() async {
    final response = await _apiClient.get('/barbeiros');
    if (response.statusCode != 200) {
      throw Exception('Erro ao carregar barbeiros (${response.statusCode}): ${response.body}');
    }
    return ApiClient.extractHateoasList(response.body)
        .map((json) => Barbeiro.fromJson(Map<String, dynamic>.from(json as Map)))
        .toList();
  }

  Future<Barbeiro> buscarPorId(String id) async {
    final response = await _apiClient.get('/barbeiros/$id');
    if (response.statusCode != 200) {
      throw Exception('Erro ao carregar barbeiro (${response.statusCode}): ${response.body}');
    }
    return Barbeiro.fromJson(ApiClient.decodeObject(response.body));
  }

  Future<List<Map<String, dynamic>>> buscarAgenda(
    String barbeiroId,
    DateTime data,
  ) async {
    final dataFormatada = data.toIso8601String().split('T').first;
    final response = await _apiClient.get('/barbeiros/$barbeiroId/agenda?data=$dataFormatada');
    if (response.statusCode != 200) {
      throw Exception('Erro ao carregar agenda (${response.statusCode}): ${response.body}');
    }
    return ApiClient.extractHateoasList(response.body)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  Future<void> atualizarHorarios(String barbeiroId, List<String> horarios) async {
    final response = await _apiClient.put('/barbeiros/$barbeiroId/horarios', {
      'horariosDisponiveis': horarios,
    });
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Erro ao atualizar horários (${response.statusCode}): ${response.body}');
    }
  }
}