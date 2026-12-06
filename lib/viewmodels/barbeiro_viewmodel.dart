import 'package:flutter/material.dart';
import '../models/agendamento.dart';
import '../models/barbeiro.dart';
import '../repositories/barbeiro_repository.dart';

class BarbeiroViewModel extends ChangeNotifier {
  final BarbeiroRepository _repository;

  BarbeiroViewModel({BarbeiroRepository? repository})
      : _repository = repository ?? BarbeiroRepository();

  List<Barbeiro> barbeiros = [];
  List<Agendamento> agendaDoDia = [];
  DateTime dataSelecionada = DateTime.now();

  bool isLoading = false;
  String? erro;

  Future<void> carregarBarbeiros({bool forceRefresh = false}) async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      barbeiros = await _repository.listarBarbeiros(forceRefresh: forceRefresh);
    } catch (e) {
      erro = 'Erro ao carregar barbeiros: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> carregarAgenda(
  String barbeiroId, {
  DateTime? data,
  String? barbeiroNome,
}) async {
  if (data != null) dataSelecionada = data;
  isLoading = true;
  erro = null;
  notifyListeners();

  try {
    agendaDoDia = await _repository.buscarAgenda(
      barbeiroId,
      dataSelecionada,
      barbeiroNome: barbeiroNome,
    );
  } catch (e) {
    erro = 'Erro ao carregar agenda: $e';
  } finally {
    isLoading = false;
    notifyListeners();
  }
}

  Future<bool> atualizarHorarios(String barbeiroId, List<String> horarios) async {
    try {
      await _repository.atualizarHorarios(barbeiroId, horarios);
      await carregarBarbeiros(forceRefresh: true);
      return true;
    } catch (e) {
      erro = 'Erro ao atualizar horários: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> cadastrarBarbeiro({
    required String nome,
    required String email,
    required String telefone,
    required String senha,
    required List<int> servicos,
  }) async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      await _repository.cadastrarBarbeiro(
        nome: nome,
        email: email,
        telefone: telefone,
        senha: senha,
        servicos: servicos,
      );
      await carregarBarbeiros(forceRefresh: true);
      return true;
    } catch (e) {
      erro = 'Erro ao cadastrar barbeiro: $e';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> alternarStatusBarbeiro(String id, bool ativar) async {
    try {
      await _repository.alterarStatusBarbeiro(id, ativar);
      await carregarBarbeiros(forceRefresh: true);
      return true;
    } catch (e) {
      erro = 'Erro ao alterar status do barbeiro: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> excluirBarbeiro(String id) async {
    try {
      await _repository.excluirBarbeiro(id);
      await carregarBarbeiros(forceRefresh: true);
      return true;
    } catch (e) {
      erro = 'Erro ao excluir barbeiro: $e';
      notifyListeners();
      return false;
    }
  }
}
