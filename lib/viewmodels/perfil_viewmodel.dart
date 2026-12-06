import 'package:flutter/material.dart';
import '../models/usuario.dart';
import '../repositories/usuario_repository.dart';

class PerfilViewModel extends ChangeNotifier {
  final UsuarioRepository _repository;

  PerfilViewModel({UsuarioRepository? repository})
      : _repository = repository ?? UsuarioRepository();

  bool _isLoading = false;
  String? _erro;

  bool get isLoading => _isLoading;
  String? get erro => _erro;

  Future<Usuario?> atualizarPerfil(
    Usuario usuario, {
    List<int> servicos = const [],
  }) async {
    if (usuario.id == null) return null;
    _isLoading = true;
    _erro = null;
    notifyListeners();

    try {
      final atualizado = await _repository.atualizarPerfil(
        usuario,
        servicos: servicos,
      );

      _isLoading = false;
      notifyListeners();
      return atualizado;
    } catch (e) {
      _erro = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }
}