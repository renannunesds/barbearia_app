import 'package:flutter/material.dart';
import '../models/agendamento.dart';
import '../models/barbeiro.dart';
import '../models/pagamento.dart';
import '../models/servico.dart';
import '../repositories/agendamento_repository.dart';

class AgendamentoViewModel extends ChangeNotifier {
  final AgendamentoRepository _repository;

  AgendamentoViewModel({AgendamentoRepository? repository})
      : _repository = repository ?? AgendamentoRepository();

  static const List<String> _gradeHorariosPadrao = [
    '08:00',
    '09:00',
    '10:00',
    '11:00',
    '14:00',
    '15:00',
    '16:00',
    '17:00',
    '18:00',
  ];

  List<Agendamento> _agendamentos = [];
  List<String> _horariosOcupados = [];
  Barbeiro? _barbeiroSelecionado;
  List<Servico> _servicosSelecionados = [];
  DateTime _dataSelecionada = DateTime.now();
  String? _horarioSelecionado;
  String? _barbeiroIdSelecionado;
  bool _isLoading = false;
  bool _isLoadingHorarios = false;
  String? _erro;

  List<Agendamento> get agendamentos => _agendamentos;
  List<String> get horariosOcupados => _horariosOcupados;
  Barbeiro? get barbeiroSelecionado => _barbeiroSelecionado;
  List<Servico> get servicosSelecionados => _servicosSelecionados;
  Servico? get servicoSelecionado =>
      _servicosSelecionados.isNotEmpty ? _servicosSelecionados.first : null;
  double get valorTotalSelecionado =>
      _servicosSelecionados.fold(0.0, (soma, s) => soma + s.preco);
  DateTime get dataSelecionada => _dataSelecionada;
  String? get horarioSelecionado => _horarioSelecionado;
  bool get isLoading => _isLoading;
  bool get isLoadingHorarios => _isLoadingHorarios;
  String? get erro => _erro;

  List<String> get horariosDisponiveis {
    final agora = DateTime.now();
    final ehHoje = _dataSelecionada.year == agora.year &&
        _dataSelecionada.month == agora.month &&
        _dataSelecionada.day == agora.day;

    return _gradeHorariosPadrao.where((hora) {
      if (_horariosOcupados.contains(hora)) return false;

      if (ehHoje) {
        final partes = hora.split(':');
        final horaSlot = int.tryParse(partes.first) ?? 0;
        final minutoSlot =
            partes.length > 1 ? (int.tryParse(partes[1]) ?? 0) : 0;

        final horarioNoHoje = DateTime(
          agora.year,
          agora.month,
          agora.day,
          horaSlot,
          minutoSlot,
        );

        if (!horarioNoHoje.isAfter(agora)) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  List<Agendamento> get agendamentosAtivos => _agendamentos
      .where((a) =>
          a.status.toUpperCase() != 'CANCELADO' &&
          a.status.toUpperCase() != 'CONCLUIDO')
      .toList();

  List<Agendamento> get historicoFinalizado => _agendamentos
      .where((a) =>
          a.status.toUpperCase() == 'CANCELADO' ||
          a.status.toUpperCase() == 'CONCLUIDO')
      .toList();

  void limparSelecao() {
    _barbeiroSelecionado = null;
    _servicosSelecionados = [];
    _dataSelecionada = DateTime.now();
    _horarioSelecionado = null;
    _barbeiroIdSelecionado = null;
    _horariosOcupados = [];
    _erro = null;
    notifyListeners();
  }

  Future<void> selecionarBarbeiro(Barbeiro barbeiro) async {
    _barbeiroSelecionado = barbeiro;
    _barbeiroIdSelecionado = barbeiro.id;
    _servicosSelecionados = [];
    _horarioSelecionado = null;
    notifyListeners();
    await buscarHorariosOcupados(
      barbeiro.id,
      _dataSelecionada,
      barbeiroNome: barbeiro.nome,
    );
  }

  void alternarServico(Servico servico) {
    final existe = _servicosSelecionados.any((s) => s.id == servico.id);
    if (existe) {
      _servicosSelecionados.removeWhere((s) => s.id == servico.id);
    } else {
      _servicosSelecionados.add(servico);
    }
    notifyListeners();
  }

  void selecionarServico(Servico servico) {
    _servicosSelecionados = [servico];
    notifyListeners();
  }

  Future<void> selecionarData(DateTime novaData, {String? barbeiroId}) async {
    _dataSelecionada = novaData;
    _horarioSelecionado = null;
    final idAlvo =
        barbeiroId ?? _barbeiroSelecionado?.id ?? _barbeiroIdSelecionado;
    notifyListeners();

    if (idAlvo != null && idAlvo.isNotEmpty) {
      await buscarHorariosOcupados(
        idAlvo,
        novaData,
        barbeiroNome: _barbeiroSelecionado?.nome,
      );
    }
  }

  void selecionarHorario(String horario) {
    _horarioSelecionado = horario;
    notifyListeners();
  }

  Future<void> buscarHorariosOcupados(
    String barbeiroId,
    DateTime data, {
    String? barbeiroNome,
  }) async {
    _barbeiroIdSelecionado = barbeiroId;
    _isLoadingHorarios = true;
    notifyListeners();

    try {
      _horariosOcupados = await _repository.buscarHorariosOcupados(
        barbeiroId,
        data,
        barbeiroNome: barbeiroNome,
      );
    } catch (_) {
      _horariosOcupados = [];
    } finally {
      _isLoadingHorarios = false;
      notifyListeners();
    }
  }

  Future<Agendamento?> confirmarAgendamento({
    required int clienteId,
    String? clienteNome,
    String? observacoes,
  }) async {
    final barbeiro = _barbeiroSelecionado;
    final horario = _horarioSelecionado;

    if (barbeiro == null || _servicosSelecionados.isEmpty || horario == null) {
      _erro = 'Selecione barbeiro, pelo menos um serviço, data e horário.';
      notifyListeners();
      return null;
    }

    _isLoading = true;
    _erro = null;
    notifyListeners();

    try {
      final partesHora = horario.split(':');
      final hora = int.tryParse(partesHora.first) ?? 9;
      final minuto =
          partesHora.length > 1 ? (int.tryParse(partesHora[1]) ?? 0) : 0;

      var dataHoraAtual = DateTime(
        _dataSelecionada.year,
        _dataSelecionada.month,
        _dataSelecionada.day,
        hora,
        minuto,
      );

      Agendamento? primeiroCriado;
      for (final servico in _servicosSelecionados) {
        final novo = Agendamento(
          clienteId: clienteId,
          clienteNome: clienteNome,
          barbeiroId: barbeiro.id,
          barbeiroNome: barbeiro.nome,
          servicoId: servico.id,
          servicoNome: servico.nome,
          valorTotal: servico.preco,
          dataHora: dataHoraAtual,
          status: 'AGENDADO',
          pago: false,
          observacoes:
              observacoes?.trim().isEmpty == true ? null : observacoes?.trim(),
        );

        final criado = await _repository.criarAgendamento(novo);
        primeiroCriado ??= criado;
        _agendamentos = [criado, ..._agendamentos];

        final duracao =
            servico.duracaoMinutos > 0 ? servico.duracaoMinutos : 30;
        dataHoraAtual = dataHoraAtual.add(Duration(minutes: duracao));
      }

      _agendamentos.sort((a, b) => b.dataHora.compareTo(a.dataHora));
      _isLoading = false;
      notifyListeners();

      if (primeiroCriado != null && _servicosSelecionados.length > 1) {
        return primeiroCriado.copyWith(
          servicoNome: _servicosSelecionados.map((s) => s.nome).join(', '),
          valorTotal: valorTotalSelecionado,
        );
      }
      return primeiroCriado;
    } catch (e) {
      _erro = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<void> carregarAgendamentosCliente(
    int clienteId, {
    String? clienteNome,
    List<Pagamento> pagamentos = const [],
  }) async {
    _isLoading = true;
    _erro = null;
    notifyListeners();

    try {
      final lista = await _repository.listarPorCliente(
        clienteId,
        clienteNome: clienteNome,
      );
      _agendamentos = _aplicarStatusPagamentos(lista, pagamentos);
    } catch (e) {
      _erro = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void sincronizarPagamentos(List<Pagamento> pagamentos) {
    if (_agendamentos.isEmpty) return;
    _agendamentos = _aplicarStatusPagamentos(_agendamentos, pagamentos);
    notifyListeners();
  }

  void marcarComoPago(int? agendamentoId) {
    if (agendamentoId == null) return;
    var alterou = false;

    _agendamentos = _agendamentos.map((item) {
      if (item.id == agendamentoId) {
        alterou = true;
        return item.copyWith(pago: true);
      }
      return item;
    }).toList();

    if (alterou) {
      notifyListeners();
    }
  }

  Future<bool> criarAgendamento(Agendamento novo) async {
    _isLoading = true;
    _erro = null;
    notifyListeners();

    try {
      final criado = await _repository.criarAgendamento(novo);
      _agendamentos = [criado, ..._agendamentos];
      _agendamentos.sort((a, b) => b.dataHora.compareTo(a.dataHora));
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

  Future<bool> cancelarAgendamento(int id) async {
    _isLoading = true;
    _erro = null;
    notifyListeners();

    try {
      await _repository.cancelarAgendamento(id);
      _agendamentos.removeWhere((a) => a.id == id);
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

  List<Agendamento> _aplicarStatusPagamentos(
    List<Agendamento> lista,
    List<Pagamento> pagamentos,
  ) {
    final agora = DateTime.now();
    final idsPagos = <int>{};
    for (final p in pagamentos) {
      final statusUpper = p.status.trim().toUpperCase();
      final estaPago = statusUpper == 'PAGO' || statusUpper.isEmpty;
      final agId = p.agendamentoId;
      if (estaPago && agId != null) {
        idsPagos.add(agId);
      }
    }

    return lista.map((a) {
      final idAtual = a.id;
      final jaPago = a.pago || (idAtual != null && idsPagos.contains(idAtual));
      final statusCorrigido =
          (a.status.toUpperCase() == 'CONCLUIDO' && a.dataHora.isAfter(agora))
              ? 'AGENDADO'
              : a.status;

      if (jaPago == a.pago && statusCorrigido == a.status) {
        return a;
      }
      return a.copyWith(pago: jaPago, status: statusCorrigido);
    }).toList();
  }
}