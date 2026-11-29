import '../core/api_client.dart';
import '../models/usuario.dart';

class UsuarioService {
  final ApiClient _client = ApiClient();

  Future<Usuario> atualizarCliente(int id, Usuario usuario) async {
    final response = await _client.put('/clientes/$id', usuario.toJson());
    if (response.statusCode == 200) {
      return Usuario.fromJson(ApiClient.decodeObject(response.body), perfil: 'CLIENTE');
    }
    throw Exception('Erro ao atualizar perfil (${response.statusCode})');
  }

  Future<void> deletarCliente(int id) async {
    final response = await _client.delete('/clientes/$id');
    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception('Erro ao excluir conta (${response.statusCode})');
    }
  }
}