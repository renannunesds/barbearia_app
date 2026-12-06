import '../models/usuario.dart';
import '../services/usuario_service.dart';

class UsuarioRepository {
  final UsuarioService _service;

  UsuarioRepository({UsuarioService? service})
      : _service = service ?? UsuarioService();

  /// Atualiza o perfil no endpoint correto conforme o tipo de usuário
  /// (cliente ou barbeiro).
  Future<Usuario> atualizarPerfil(
    Usuario usuario, {
    List<int> servicos = const [],
  }) async {
    final id = usuario.id;
    if (id == null) {
      throw Exception('Usuário sem identificador para atualizar o perfil.');
    }

    final isBarbeiro = usuario.perfil.toUpperCase() == 'BARBEIRO';
    if (isBarbeiro) {
      return _service.atualizarBarbeiro(id, usuario, servicos: servicos);
    }
    return _service.atualizarCliente(id, usuario);
  }
}
