import 'package:flutter/material.dart';
import '../models/usuario.dart';
import '../services/usuario_service.dart';

class PerfilViewModel extends ChangeNotifier {
  final UsuarioService _service = UsuarioService();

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
      final isBarbeiro = usuario.perfil.toUpperCase() == 'BARBEIRO';
      final atualizado = isBarbeiro
          ? await _service.atualizarBarbeiro(
              usuario.id!,
              usuario,
              servicos: servicos,
            )
          : await _service.atualizarCliente(usuario.id!, usuario);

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