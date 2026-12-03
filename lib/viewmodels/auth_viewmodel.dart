import 'package:flutter/material.dart';
import '../models/usuario.dart';
import '../repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _repository;

  Usuario? _usuarioLogado;
  bool _isLoading = false;
  String? _erro;

  AuthViewModel(this._repository) {
    verificarSessaoSalva();
  }

  Usuario? get usuarioLogado => _usuarioLogado;
  bool get isLoading => _isLoading;
  String? get erro => _erro;
  bool get isAutenticado => _usuarioLogado != null;

  Future<void> verificarSessaoSalva() async {
    _usuarioLogado = await _repository.recuperarSessaoSalva();
    notifyListeners();
  }

  Future<bool> login(
    String email,
    String senha, {
    String perfil = 'CLIENTE',
  }) async {
    _isLoading = true;
    _erro = null;
    notifyListeners();

    try {
      if (email.trim().isEmpty || senha.trim().length < 6) {
        throw Exception(
          'Informe um e-mail válido e senha com no mínimo 6 caracteres.',
        );
      }

      _usuarioLogado = await _repository.login(email);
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

      _usuarioLogado = await _repository.cadastrarCliente(novo);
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

  Future<void> atualizarUsuarioLocal(Usuario atualizado) async {
    _usuarioLogado = atualizado;
    await _repository.salvarSessao(atualizado);
    notifyListeners();
  }

  Future<void> logout() async {
    await _repository.logout();
    _usuarioLogado = null;
    _erro = null;
    notifyListeners();
  }
}