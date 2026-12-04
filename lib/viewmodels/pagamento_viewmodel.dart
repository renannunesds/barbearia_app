import 'package:flutter/material.dart';
import '../models/agendamento.dart';
import '../models/pagamento.dart';
import '../repositories/pagamento_repository.dart';

class PagamentoViewModel extends ChangeNotifier {
  final PagamentoRepository _repository;

  PagamentoViewModel({PagamentoRepository? repository})
      : _repository = repository ?? PagamentoRepository();

  List<Pagamento> pagamentos = [];
  Pagamento? ultimoPagamento;
  String metodoSelecionado = 'PIX';

  bool isLoading = false;
  String? erro;

  void selecionarMetodo(String metodo) {
    metodoSelecionado = metodo;
    erro = null;
    notifyListeners();
  }

  Future<Pagamento?> processarPagamento({
    required Agendamento agendamento,
    required int clienteId,
  }) async {
    if (agendamento.id == null) {
      erro = 'Agendamento inválido para pagamento.';
      notifyListeners();
      return null;
    }

    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      final isDinheiro = metodoSelecionado == 'DINHEIRO';

      final novoPagamento = Pagamento(
        agendamentoId: agendamento.id!,
        clienteId: clienteId,
        valor: agendamento.valorTotal,
        metodoPagamento: metodoSelecionado,
        status: isDinheiro ? 'PENDENTE' : 'PAGO',
        dataPagamento: DateTime.now(),
      );

      final registrado = await _repository.registrarPagamento(novoPagamento);
      ultimoPagamento = registrado;
      pagamentos.insert(0, registrado);
      return registrado;
    } catch (e) {
      erro = e.toString().replaceFirst('Exception: ', '');
      return null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> carregarPagamentosCliente(int clienteId) async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      pagamentos = await _repository.listarPorCliente(clienteId);
    } catch (e) {
      erro = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void limparEstado() {
    ultimoPagamento = null;
    metodoSelecionado = 'PIX';
    erro = null;
    notifyListeners();
  }
}