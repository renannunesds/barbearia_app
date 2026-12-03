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
  Servico? _servicoSelecionado;
  DateTime _dataSelecionada = DateTime.now();
  String? _horarioSelecionado;
  String? _barbeiroIdSelecionado;
  bool _isLoading = false;
  bool _isLoadingHorarios = false;
  String? _erro;

  List<Agendamento> get agendamentos => _agendamentos;
  List<String> get horariosOcupados => _horariosOcupados;
  Barbeiro? get barbeiroSelecionado => _barbeiroSelecionado;
  Servico? get servicoSelecionado => _servicoSelecionado;
  DateTime get dataSelecionada => _dataSelecionada;
  String? get horarioSelecionado => _horarioSelecionado;
  bool get isLoading => _isLoading;
  bool get isLoadingHorarios => _isLoadingHorarios;
  String? get erro => _erro;

  List<String> get horariosDisponiveis => _gradeHorariosPadrao
      .where((hora) => !_horariosOcupados.contains(hora))
      .toList();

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
    _servicoSelecionado = null;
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
    _horarioSelecionado = null;
    notifyListeners();
    await buscarHorariosOcupados(barbeiro.id, _dataSelecionada);
  }

  void selecionarServico(Servico servico) {
    _servicoSelecionado = servico;
    notifyListeners();
  }

  Future<void> selecionarData(DateTime novaData, {String? barbeiroId}) async {
    _dataSelecionada = novaData;
    _horarioSelecionado = null;
    final idAlvo = barbeiroId ?? _barbeiroSelecionado?.id ?? _barbeiroIdSelecionado;
    notifyListeners();

    if (idAlvo != null && idAlvo.isNotEmpty) {
      await buscarHorariosOcupados(idAlvo, novaData);
    }
  }

  void selecionarHorario(String horario) {
    _horarioSelecionado = horario;
    notifyListeners();
  }

  Future<void> buscarHorariosOcupados(String barbeiroId, DateTime data) async {
    _barbeiroIdSelecionado = barbeiroId;
    _isLoadingHorarios = true;
    notifyListeners();

    try {
      _horariosOcupados =
          await _repository.buscarHorariosOcupados(barbeiroId, data);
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
    final servico = _servicoSelecionado;
    final horario = _horarioSelecionado;

    if (barbeiro == null || servico == null || horario == null) {
      _erro = 'Selecione barbeiro, serviço, data e horário.';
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

      final dataHoraAgendada = DateTime(
        _dataSelecionada.year,
        _dataSelecionada.month,
        _dataSelecionada.day,
        hora,
        minuto,
      );

      final novo = Agendamento(
        clienteId: clienteId,
        clienteNome: clienteNome,
        barbeiroId: barbeiro.id,
        barbeiroNome: barbeiro.nome,
        servicoId: servico.id,
        servicoNome: servico.nome,
        valorTotal: servico.preco,
        dataHora: dataHoraAgendada,
        status: 'AGENDADO',
        pago: false,
        observacoes:
            observacoes?.trim().isEmpty == true ? null : observacoes?.trim(),
      );

      final criado = await _repository.criarAgendamento(novo);
      _agendamentos = [criado, ..._agendamentos];
      _agendamentos.sort((a, b) => b.dataHora.compareTo(a.dataHora));
      _isLoading = false;
      notifyListeners();
      return criado;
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
      final atualizado = await _repository.cancelarAgendamento(id);
      _agendamentos = _agendamentos
          .map((a) => a.id == id ? atualizado.copyWith(pago: a.pago) : a)
          .toList();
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
      return jaPago == a.pago ? a : a.copyWith(pago: jaPago);
    }).toList();
  }
}