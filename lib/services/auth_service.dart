import '../core/api_client.dart';
import '../models/usuario.dart';

class AuthService {
  final ApiClient _client = ApiClient();

  /// Busca o usuário pelo e-mail em /clientes, /barbeiros ou /usuarios
  Future<Usuario> login(String email) async {
    final emailNormalizado = email.trim().toLowerCase();

    // 1. Tenta localizar nos clientes cadastrados
    final resClientes = await _client.get('/clientes?size=100');
    if (resClientes.statusCode == 200) {
      final lista = ApiClient.extractHateoasList(resClientes.body);
      for (final item in lista) {
        final usuario = Usuario.fromJson(item, perfil: 'CLIENTE');
        if (usuario.email.toLowerCase() == emailNormalizado) {
          return usuario;
        }
      }
    }

    // 2. Tenta localizar nos barbeiros cadastrados
    final resBarbeiros = await _client.get('/barbeiros?size=100');
    if (resBarbeiros.statusCode == 200) {
      final lista = ApiClient.extractHateoasList(resBarbeiros.body);
      for (final item in lista) {
        final usuario = Usuario.fromJson(item, perfil: 'BARBEIRO');
        if (usuario.email.toLowerCase() == emailNormalizado) {
          return usuario;
        }
      }
    }

    // 3. Tenta localizar nos usuários/funcionários cadastrados
    final resUsuarios = await _client.get('/usuarios?size=100');
    if (resUsuarios.statusCode == 200) {
      final lista = ApiClient.extractHateoasList(resUsuarios.body);
      for (final item in lista) {
        final usuario = Usuario.fromJson(item, perfil: 'BARBEIRO');
        if (usuario.email.toLowerCase() == emailNormalizado) {
          return usuario;
        }
      }
    }

    throw Exception('E-mail não encontrado. Verifique os dados ou cadastre-se.');
  }

  /// Cadastra um novo cliente via POST /clientes
  Future<Usuario> cadastrarCliente(Usuario novoCliente) async {
    final response = await _client.post('/clientes', novoCliente.toJson());

    if (response.statusCode == 201 || response.statusCode == 200) {
      final data = ApiClient.decodeObject(response.body);
      return Usuario.fromJson(data, perfil: 'CLIENTE');
    }

    throw Exception('Erro ao cadastrar cliente (${response.statusCode}): ${response.body}');
  }
}