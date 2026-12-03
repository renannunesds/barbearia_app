class Agendamento {
  final int? id;
  final int clienteId;
  final String? clienteNome;
  final String barbeiroId;
  final String? barbeiroNome;
  final String servicoId;
  final String? servicoNome;
  final double valorTotal;
  final DateTime dataHora;
  final String status; // 'AGENDADO', 'CONFIRMADO', 'CONCLUIDO', 'CANCELADO'
  final bool pago;
  final String? observacoes;

  const Agendamento({
    this.id,
    required this.clienteId,
    this.clienteNome,
    required this.barbeiroId,
    this.barbeiroNome,
    required this.servicoId,
    this.servicoNome,
    required this.valorTotal,
    required this.dataHora,
    this.status = 'AGENDADO',
    this.pago = false,
    this.observacoes,
  });

  String get dataFormatada {
    final dia = dataHora.day.toString().padLeft(2, '0');
    final mes = dataHora.month.toString().padLeft(2, '0');
    return '$dia/$mes/${dataHora.year}';
  }

  String get horarioFormatado {
    final hora = dataHora.hour.toString().padLeft(2, '0');
    final minuto = dataHora.minute.toString().padLeft(2, '0');
    return '$hora:$minuto';
  }

  bool get podeCancelar =>
      status.toUpperCase() == 'AGENDADO' || status.toUpperCase() == 'CONFIRMADO';

  bool get podePagar => !pago && status.toUpperCase() != 'CANCELADO';

  factory Agendamento.fromJson(Map<String, dynamic> json) {
    final clienteObj = json['cliente'] is Map<String, dynamic>
        ? json['cliente'] as Map<String, dynamic>
        : null;
    final barbeiroObj = json['barbeiro'] is Map<String, dynamic>
        ? json['barbeiro'] as Map<String, dynamic>
        : null;
    final servicoObj = json['servico'] is Map<String, dynamic>
        ? json['servico'] as Map<String, dynamic>
        : null;

    final rawClienteId =
        json['idCliente'] ?? json['clienteId'] ?? clienteObj?['id'] ?? 0;
    final parsedClienteId = rawClienteId is int
        ? rawClienteId
        : int.tryParse(rawClienteId.toString()) ?? 0;

    final rawId = json['idAgendamento'] ?? json['id'];
    final parsedId = rawId == null
        ? null
        : (rawId is int ? rawId : int.tryParse(rawId.toString()));

    final rawValor = json['valorTotal'] ??
        json['valor'] ??
        servicoObj?['preco'] ??
        0.0;

    return Agendamento(
      id: parsedId,
      clienteId: parsedClienteId,
      clienteNome: (json['nomeCliente'] ??
              json['clienteNome'] ??
              clienteObj?['nome'])
          ?.toString(),
      barbeiroId: (json['idBarbeiro'] ??
              json['barbeiroId'] ??
              barbeiroObj?['id'] ??
              '')
          .toString(),
      barbeiroNome: (json['nomeBarbeiro'] ??
              json['barbeiroNome'] ??
              barbeiroObj?['nome'])
          ?.toString(),
      servicoId: (json['idServico'] ??
              json['servicoId'] ??
              servicoObj?['id'] ??
              '')
          .toString(),
      servicoNome: (json['nomeServico'] ??
              json['servicoNome'] ??
              servicoObj?['nome'])
          ?.toString(),
      valorTotal: (rawValor as num?)?.toDouble() ?? 0.0,
      dataHora: _parseDataHora(json),
      status: (json['status'] as String? ?? 'AGENDADO').toUpperCase(),
      pago: json['pago'] as bool? ??
          (json['statusPagamento']?.toString().toUpperCase() == 'PAGO'),
      observacoes: json['observacoes']?.toString(),
    );
  }

  static DateTime _parseDataHora(Map<String, dynamic> json) {
    final rawDataHora = json['dataHora'] ?? json['dataAgendamento'];
    if (rawDataHora != null) {
      final parsed = DateTime.tryParse(rawDataHora.toString());
      if (parsed != null) {
        return parsed.isUtc ? parsed.toLocal() : parsed;
      }
    }

    final dataStr = json['data']?.toString();
    final horaStr = json['horario']?.toString() ?? '09:00:00';
    if (dataStr != null) {
      final combined = DateTime.tryParse('${dataStr}T$horaStr');
      if (combined != null) return combined;
    }

    return DateTime.now();
  }

  Map<String, dynamic> toJson() {
    final barbId = int.tryParse(barbeiroId) ?? barbeiroId;
    final servId = int.tryParse(servicoId) ?? servicoId;

    final dataStr =
        '${dataHora.year}-${dataHora.month.toString().padLeft(2, '0')}-${dataHora.day.toString().padLeft(2, '0')}';
    final horarioStr =
        '${dataHora.hour.toString().padLeft(2, '0')}:${dataHora.minute.toString().padLeft(2, '0')}:00';

    return {
      'data': dataStr,
      'horario': horarioStr,
      'idCliente': clienteId,
      'idBarbeiro': barbId,
      'idServico': servId,
    };
  }

  Agendamento copyWith({
    int? id,
    int? clienteId,
    String? clienteNome,
    String? barbeiroId,
    String? barbeiroNome,
    String? servicoId,
    String? servicoNome,
    double? valorTotal,
    DateTime? dataHora,
    String? status,
    bool? pago,
    String? observacoes,
  }) {
    return Agendamento(
      id: id ?? this.id,
      clienteId: clienteId ?? this.clienteId,
      clienteNome: clienteNome ?? this.clienteNome,
      barbeiroId: barbeiroId ?? this.barbeiroId,
      barbeiroNome: barbeiroNome ?? this.barbeiroNome,
      servicoId: servicoId ?? this.servicoId,
      servicoNome: servicoNome ?? this.servicoNome,
      valorTotal: valorTotal ?? this.valorTotal,
      dataHora: dataHora ?? this.dataHora,
      status: status ?? this.status,
      pago: pago ?? this.pago,
      observacoes: observacoes ?? this.observacoes,
    );
  }
}