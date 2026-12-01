import '../core/api_client.dart';
import '../models/produto.dart';

class ProdutoService {
  final ApiClient _apiClient;

  ProdutoService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<List<Produto>> listarProdutos() async {
    final response = await _apiClient.get('/produtos');
    if (response.statusCode != 200) {
      throw Exception('Erro ao carregar produtos (${response.statusCode}): ${response.body}');
    }
    return ApiClient.extractHateoasList(response.body)
        .map((json) => Produto.fromJson(Map<String, dynamic>.from(json as Map)))
        .toList();
  }

  Future<Produto> criarProduto(Produto produto) async {
    final response = await _apiClient.post('/produtos', produto.toJson());
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Erro ao criar produto (${response.statusCode}): ${response.body}');
    }
    return Produto.fromJson(ApiClient.decodeObject(response.body));
  }

  Future<Produto> atualizarProduto(Produto produto) async {
    final response = await _apiClient.put('/produtos/${produto.id}', produto.toJson());
    if (response.statusCode != 200) {
      throw Exception('Erro ao atualizar produto (${response.statusCode}): ${response.body}');
    }
    return Produto.fromJson(ApiClient.decodeObject(response.body));
  }

  Future<void> deletarProduto(String id) async {
    final response = await _apiClient.delete('/produtos/$id');
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Erro ao excluir produto (${response.statusCode}): ${response.body}');
    }
  }
}