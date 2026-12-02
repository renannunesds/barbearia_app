import 'package:flutter/material.dart';
import '../models/agendamento.dart';
import '../models/barbeiro.dart';
import '../models/servico.dart';
import '../repositories/agendamento_repository.dart';

class AgendamentoViewModel extends ChangeNotifier {
  final AgendamentoRepository _repository;

  AgendamentoViewModel({AgendamentoRepository? repository})
      : _repository = repository ?? AgendamentoRepository();

  static const List<String> _horariosPadrao = [
    '09:00',
    '10:00',
    '11:00',
    '14:00',
    '15:00',
    '16:00',
    '17:00',
    '18:00',
  ];

  List<Agendamento> agendamentos = [];
  List<String> horariosOcupados = [];

  Barbeiro? barbeiroSelecionado;
  Servico? servicoSelecionado;
  DateTime dataSelecionada = DateTime.now();
  String? horarioSelecionado;

  bool isLoading = false;
  bool isLoadingHorarios = false;
  String? erro;

  List<Agendamento> get agendamentosAtivos => agendamentos
      .where((a) => a.status != 'CANCELADO' && a.status != 'CONCLUIDO')
      .toList();

  List<Agendamento> get historicoFinalizado => agendamentos
      .where((a) => a.status == 'CANCELADO' || a.status == 'CONCLUIDO')
      .toList();

  List<String> get horariosDisponiveis {
    final base = (barbeiroSelecionado != null &&
            barbeiroSelecionado!.horariosDisponiveis.isNotEmpty)
        ? barbeiroSelecionado!.horariosDisponiveis
        : _horariosPadrao;

    final agora = DateTime.now();
    final isHoje = dataSelecionada.year == agora.year &&
        dataSelecionada.month == agora.month &&
        dataSelecionada.day == agora.day;

    return base.where((hora) {
      if (horariosOcupados.contains(hora)) return false;

      if (isHoje) {
        final partes = hora.split(':');
        if (partes.length == 2) {
          final h = int.tryParse(partes[0]) ?? 0;
          final m = int.tryParse(partes[1]) ?? 0;
          final slot = DateTime(agora.year, agora.month, agora.day, h, m);
          if (slot.isBefore(agora)) return false;
        }
      }
      return true;
    }).toList();
  }

  Future<void> selecionarBarbeiro(Barbeiro? barbeiro) async {
    barbeiroSelecionado = barbeiro;
    horarioSelecionado = null;
    notifyListeners();
    await carregarHorariosOcupados();
  }

  void selecionarServico(Servico? servico) {
    servicoSelecionado = servico;
    notifyListeners();
  }

  Future<void> selecionarData(DateTime novaData) async {
    dataSelecionada = novaData;
    horarioSelecionado = null;
    notifyListeners();
    await carregarHorariosOcupados();
  }

  void selecionarHorario(String? horario) {
    horarioSelecionado = horario;
    notifyListeners();
  }

  Future<void> carregarHorariosOcupados() async {
    if (barbeiroSelecionado == null) {
      horariosOcupados = [];
      notifyListeners();
      return;
    }

    isLoadingHorarios = true;
    notifyListeners();

    try {
      horariosOcupados = await _repository.buscarHorariosOcupados(
        barbeiroSelecionado!.id,
        dataSelecionada,
      );
    } catch (_) {
      horariosOcupados = [];
    } finally {
      isLoadingHorarios = false;
      notifyListeners();
    }
  }

  Future<Agendamento?> confirmarAgendamento({
    required int clienteId,
    String? clienteNome,
    String? observacoes,
  }) async {
    if (barbeiroSelecionado == null ||
        servicoSelecionado == null ||
        horarioSelecionado == null) {
      erro = 'Selecione barbeiro, serviço, data e horário antes de confirmar.';
      notifyListeners();
      return null;
    }

    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      final partesHora = horarioSelecionado!.split(':');
      final dataHoraFinal = DateTime(
        dataSelecionada.year,
        dataSelecionada.month,
        dataSelecionada.day,
        int.parse(partesHora[0]),
        int.parse(partesHora[1]),
      );

      final novo = Agendamento(
        clienteId: clienteId,
        clienteNome: clienteNome,
        barbeiroId: barbeiroSelecionado!.id,
        barbeiroNome: barbeiroSelecionado!.nome,
        servicoId: servicoSelecionado!.id,
        servicoNome: servicoSelecionado!.nome,
        valorTotal: servicoSelecionado!.preco,
        dataHora: dataHoraFinal,
        observacoes: observacoes?.trim(),
      );

      final criado = await _repository.criarAgendamento(novo);

      // Garante nomes legíveis na lista local mesmo que o backend retorne apenas IDs
      final criadoCompleto = criado.copyWith(
        clienteNome: criado.clienteNome ?? clienteNome,
        barbeiroNome: criado.barbeiroNome ?? barbeiroSelecionado!.nome,
        servicoNome: criado.servicoNome ?? servicoSelecionado!.nome,
        valorTotal: criado.valorTotal > 0
            ? criado.valorTotal
            : servicoSelecionado!.preco,
      );

      agendamentos.insert(0, criadoCompleto);
      limparSelecao(notificar: false);
      return criadoCompleto;
    } catch (e) {
      erro = e.toString().replaceFirst('Exception: ', '');
      return null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> carregarAgendamentosCliente(int clienteId) async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      agendamentos = await _repository.listarPorCliente(clienteId);
    } catch (e) {
      erro = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> cancelarAgendamento(int agendamentoId) async {
    isLoading = true;
    erro = null;
    notifyListeners();

    try {
      await _repository.cancelarAgendamento(agendamentoId);
      final idx = agendamentos.indexWhere((a) => a.id == agendamentoId);
      if (idx != -1) {
        agendamentos[idx] = agendamentos[idx].copyWith(status: 'CANCELADO');
      }
      return true;
    } catch (e) {
      erro = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void marcarComoPagoLocal(int agendamentoId) {
    final idx = agendamentos.indexWhere((a) => a.id == agendamentoId);
    if (idx != -1) {
      agendamentos[idx] = agendamentos[idx].copyWith(pago: true);
      notifyListeners();
    }
  }

  void limparSelecao({bool notificar = true}) {
    barbeiroSelecionado = null;
    servicoSelecionado = null;
    dataSelecionada = DateTime.now();
    horarioSelecionado = null;
    horariosOcupados = [];
    erro = null;
    if (notificar) notifyListeners();
  }
}