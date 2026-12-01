import 'dart:convert';
import '../core/cache_service.dart';
import '../models/usuario.dart';
import '../services/auth_service.dart';

class AuthRepository {
  final AuthService _authService;
  final CacheService _cacheService;

  static const String _userKey = 'usuario_logado_cache';

  AuthRepository(this._authService, this._cacheService);

  Future<Usuario> login(String email) async {
    final usuario = await _authService.login(email);
    await salvarSessao(usuario);
    return usuario;
  }

  Future<Usuario> cadastrarCliente(Usuario novoCliente) async {
    final usuario = await _authService.cadastrarCliente(novoCliente);
    await salvarSessao(usuario);
    return usuario;
  }

  Future<void> salvarSessao(Usuario usuario) async {
    final map = usuario.toJson()
      ..['id'] = usuario.id
      ..['perfil'] = usuario.perfil;
    await _cacheService.setString(_userKey, jsonEncode(map));
  }

  Future<Usuario?> recuperarSessaoSalva() async {
    final jsonStr = await _cacheService.getString(_userKey);
    if (jsonStr == null) return null;
    final map = jsonDecode(jsonStr) as Map<String, dynamic>;
    return Usuario.fromJson(map, perfil: map['perfil'] ?? 'CLIENTE');
  }

  Future<void> logout() async {
    await _cacheService.remove(_userKey);
  }
}