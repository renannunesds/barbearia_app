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
    DateTime data, {
    String? barbeiroNome,
  }) async {
    final dataFormatada = data.toIso8601String().split('T').first;
    final response = await _apiClient.get('/agendamentos?size=100');

    if (response.statusCode != 200) {
      throw Exception('Erro ao carregar agenda (${response.statusCode}): ${response.body}');
    }

    // Busca os pagamentos para garantir o status atualizado
    final Map<String, String> statusPorAgendamento = {};
    try {
      final pagResponse = await _apiClient.get('/pagamentos?size=100');
      if (pagResponse.statusCode == 200) {
        final pagamentos = ApiClient.extractHateoasList(pagResponse.body);
        for (final p in pagamentos) {
          if (p is Map) {
            final idAg = (p['idAgendamento'] ?? p['agendamentoId'] ?? p['agendamento']?['idAgendamento'] ?? '').toString();
            final st = (p['status'] ?? '').toString().toUpperCase();
            if (idAg.isNotEmpty && st.isNotEmpty) {
              statusPorAgendamento[idAg] = st;
            }
          }
        }
      }
    } catch (_) {
      // Se falhar a busca de pagamentos, segue com o que veio do agendamento
    }

    final lista = ApiClient.extractHateoasList(response.body)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();

    return lista.where((item) {
      final idBarbeiroItem =
          item['barbeiroId']?.toString() ?? item['barbeiro']?['id']?.toString();
      final nomeBarbeiroItem =
          (item['nomeBarbeiro'] ?? item['barbeiroNome'] ?? item['barbeiro']?['nome'] ?? '').toString();
      final dataItem =
          (item['dataHora'] ?? item['dataAgendamento'] ?? item['data'] ?? '').toString();

      final mesmoId = idBarbeiroItem == barbeiroId;
      final mesmoNome = barbeiroNome != null &&
          barbeiroNome.trim().isNotEmpty &&
          nomeBarbeiroItem.trim().toLowerCase() ==
              barbeiroNome.trim().toLowerCase();

      final mesmaData = dataItem.isEmpty || dataItem.startsWith(dataFormatada);

      return (mesmoId || mesmoNome) && mesmaData;
    }).map((item) {
      final idAg = (item['idAgendamento'] ?? item['id'] ?? '').toString();
      if (statusPorAgendamento.containsKey(idAg)) {
        item['statusPagamento'] = statusPorAgendamento[idAg];
      }
      return item;
    }).toList();
  }

  Future<void> atualizarHorarios(String barbeiroId, List<String> horarios) async {
    final response = await _apiClient.put('/barbeiros/$barbeiroId/horarios', {
      'horariosDisponiveis': horarios,
    });
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Erro ao atualizar horários (${response.statusCode}): ${response.body}');
    }
  }

  Future<Barbeiro> cadastrarBarbeiro({
    required String nome,
    required String email,
    required String telefone,
    required String senha,
    List<int> servicos = const [],
  }) async {
    final response = await _apiClient.post('/barbeiros', {
      'nome': nome,
      'email': email,
      'telefone': telefone,
      'senha': senha,
      'servicos': servicos,
      'ativo': true,
    });

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Erro ao cadastrar barbeiro (${response.statusCode}): ${response.body}');
    }

    return Barbeiro.fromJson(ApiClient.decodeObject(response.body));
  }

  Future<void> alterarStatusBarbeiro(String id, bool ativar) async {
    final acao = ativar ? 'ativar' : 'desativar';
    final response = await _apiClient.patch('/barbeiros/$id/$acao');
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Erro ao $acao barbeiro (${response.statusCode}): ${response.body}');
    }
  }

  Future<void> excluirBarbeiro(String id) async {
    final response = await _apiClient.delete('/barbeiros/$id');
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Erro ao excluir barbeiro (${response.statusCode}): ${response.body}');
    }
  }
}
