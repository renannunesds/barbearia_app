import 'package:flutter/material.dart';
import '../models/usuario.dart';
import '../services/auth_service.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();

  Usuario? _usuarioLogado;
  bool _isLoading = false;
  String? _erro;

  Usuario? get usuarioLogado => _usuarioLogado;
  bool get isLoading => _isLoading;
  String? get erro => _erro;
  bool get isAutenticado => _usuarioLogado != null;

  Future<bool> login(String email, String senha) async {
    _isLoading = true;
    _erro = null;
    notifyListeners();

    try {
      if (email.trim().isEmpty || senha.trim().length < 6) {
        throw Exception('Informe um e-mail válido e senha com no mínimo 6 caracteres.');
      }

      _usuarioLogado = await _authService.login(email);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _erro = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> cadastrar({
    required String nome,
    required String email,
    required String telefone,
    required String senha,
    String? observacoes,
  }) async {
    _isLoading = true;
    _erro = null;
    notifyListeners();

    try {
      final novo = Usuario(
        nome: nome.trim(),
        email: email.trim(),
        telefone: telefone.trim(),
        senha: senha,
        observacoes: observacoes?.trim(),
        perfil: 'CLIENTE',
      );

      _usuarioLogado = await _authService.cadastrarCliente(novo);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _erro = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void atualizarUsuarioLocal(Usuario atualizado) {
    _usuarioLogado = atualizado;
    notifyListeners();
  }

  void logout() {
    _usuarioLogado = null;
    _erro = null;
    notifyListeners();
  }
}