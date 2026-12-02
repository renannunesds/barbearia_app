  import '../core/api_client.dart';
  import '../models/servico.dart';

  class ServicoService {
    final ApiClient _apiClient;

    ServicoService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

    Future<List<Servico>> listarServicos() async {
      final response = await _apiClient.get('/servicos');
      if (response.statusCode != 200) {
        throw Exception(
          'Erro ao carregar serviços (${response.statusCode}): ${response.body}',
        );
      }
      return ApiClient.extractHateoasList(response.body)
          .map((json) => Servico.fromJson(Map<String, dynamic>.from(json as Map)))
          .toList();
    }

    Future<Servico> criarServico(Servico servico) async {
      final response = await _apiClient.post('/servicos', servico.toJson());
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(
          'Erro ao criar serviço (${response.statusCode}): ${response.body}',
        );
      }
      return Servico.fromJson(ApiClient.decodeObject(response.body));
    }

    Future<Servico> atualizarServico(Servico servico) async {
      final response = await _apiClient.put(
        '/servicos/${servico.id}',
        servico.toJson(),
      );
      if (response.statusCode != 200) {
        throw Exception(
          'Erro ao atualizar serviço (${response.statusCode}): ${response.body}',
        );
      }
      return Servico.fromJson(ApiClient.decodeObject(response.body));
    }

    Future<void> deletarServico(String id) async {
      final response = await _apiClient.delete('/servicos/$id');
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception(
          'Erro ao excluir serviço (${response.statusCode}): ${response.body}',
        );
      }
    }
  }
