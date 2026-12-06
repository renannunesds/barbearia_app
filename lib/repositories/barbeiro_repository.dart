import '../core/cache_service.dart';
import '../models/agendamento.dart';
import '../models/barbeiro.dart';
import '../services/barbeiro_service.dart';

class BarbeiroRepository {
  static const _cacheKeyBarbeiros = 'lista_barbeiros';

  final BarbeiroService _service;
  final CacheService _cache;

  BarbeiroRepository({
    BarbeiroService? service,
    CacheService? cache,
  })  : _service = service ?? BarbeiroService(),
        _cache = cache ?? CacheService();

  Future<List<Barbeiro>> listarBarbeiros({bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final cached = _cache.get<List<Barbeiro>>(_cacheKeyBarbeiros);
      if (cached != null) return cached;
    }

    final barbeiros = await _service.listarBarbeiros();
    _cache.set<List<Barbeiro>>(_cacheKeyBarbeiros, barbeiros);
    return barbeiros;
  }

  Future<List<Agendamento>> buscarAgenda(
    String barbeiroId,
    DateTime data, {
    String? barbeiroNome,
  }) async {
    final itens = await _service.buscarAgenda(
      barbeiroId,
      data,
      barbeiroNome: barbeiroNome,
    );
    return itens.map(_paraAgendamento).toList();
  }

  /// Converte o JSON da agenda em [Agendamento]. O service injeta
  /// 'statusPagamento' (vindo de /pagamentos) e ele prevalece sobre 'pago'.
  Agendamento _paraAgendamento(Map<String, dynamic> json) {
    final agendamento = Agendamento.fromJson(json);
    final statusPagamento =
        (json['statusPagamento'] ?? '').toString().toUpperCase();
    if (statusPagamento == 'PAGO' && !agendamento.pago) {
      return agendamento.copyWith(pago: true);
    }
    return agendamento;
  }

  Future<void> atualizarHorarios(String barbeiroId, List<String> horarios) async {
    await _service.atualizarHorarios(barbeiroId, horarios);
    _cache.invalidate(_cacheKeyBarbeiros);
  }

  Future<Barbeiro> cadastrarBarbeiro({
    required String nome,
    required String email,
    required String telefone,
    required String senha,
    required List<int> servicos,
  }) async {
    final novo = await _service.cadastrarBarbeiro(
      nome: nome,
      email: email,
      telefone: telefone,
      senha: senha,
      servicos: servicos,
    );
    _cache.invalidate(_cacheKeyBarbeiros);
    return novo;
  }

  Future<void> alterarStatusBarbeiro(String id, bool ativar) async {
    await _service.alterarStatusBarbeiro(id, ativar);
    _cache.invalidate(_cacheKeyBarbeiros);
  }

  Future<void> excluirBarbeiro(String id) async {
    await _service.excluirBarbeiro(id);
    _cache.invalidate(_cacheKeyBarbeiros);
  }
}