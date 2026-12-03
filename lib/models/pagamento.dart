class Pagamento {
  final int? id;
  final int agendamentoId;
  final int clienteId;
  final double valor;
  final String metodoPagamento; // 'PIX', 'CARTAO_CREDITO', 'CARTAO_DEBITO', 'DINHEIRO'
  final String status; // 'PENDENTE', 'PAGO', 'ESTORNADO', 'CANCELADO'
  final DateTime? dataPagamento;
  final String? codigoTransacao;

  const Pagamento({
    this.id,
    required this.agendamentoId,
    required this.clienteId,
    required this.valor,
    required this.metodoPagamento,
    this.status = 'PAGO',
    this.dataPagamento,
    this.codigoTransacao,
  });

  String get metodoLabel {
    switch (metodoPagamento.toUpperCase()) {
      case 'PIX':
        return 'Pix';
      case 'CARTAO_CREDITO':
        return 'Cartão de Crédito';
      case 'CARTAO_DEBITO':
        return 'Cartão de Débito';
      case 'DINHEIRO':
        return 'Dinheiro no Local';
      default:
        return metodoPagamento;
    }
  }

  String get dataFormatada {
    if (dataPagamento == null) return '--/--/----';
    final dia = dataPagamento!.day.toString().padLeft(2, '0');
    final mes = dataPagamento!.month.toString().padLeft(2, '0');
    if (dataPagamento!.hour == 0 && dataPagamento!.minute == 0) {
      return '$dia/$mes/${dataPagamento!.year}';
    }
    final hora = dataPagamento!.hour.toString().padLeft(2, '0');
    final min = dataPagamento!.minute.toString().padLeft(2, '0');
    return '$dia/$mes/${dataPagamento!.year} às $hora:$min';
  }

  factory Pagamento.fromJson(Map<String, dynamic> json) {
    final agendamentoObj = json['agendamento'] is Map<String, dynamic>
        ? json['agendamento'] as Map<String, dynamic>
        : null;
    final clienteObj = json['cliente'] is Map<String, dynamic>
        ? json['cliente'] as Map<String, dynamic>
        : null;

    final rawId = json['idPagamento'] ?? json['id'];
    final parsedId = rawId == null
        ? null
        : (rawId is int ? rawId : int.tryParse(rawId.toString()));

    final rawAgId =
        json['idAgendamento'] ?? json['agendamentoId'] ?? agendamentoObj?['id'] ?? 0;
    final parsedAgId =
        rawAgId is int ? rawAgId : int.tryParse(rawAgId.toString()) ?? 0;

    final rawCliId = json['clienteId'] ?? json['idCliente'] ?? clienteObj?['id'] ?? 0;
    final parsedCliId =
        rawCliId is int ? rawCliId : int.tryParse(rawCliId.toString()) ?? 0;

    final rawValor = json['valorTotal'] ?? json['valor'] ?? 0.0;
    final rawData = json['dataPagamento'] ?? json['createdAt'];

    return Pagamento(
      id: parsedId,
      agendamentoId: parsedAgId,
      clienteId: parsedCliId,
      valor: (rawValor as num?)?.toDouble() ?? 0.0,
      metodoPagamento: (json['formaPagamento'] ??
              json['metodoPagamento'] ??
              json['metodo'] ??
              'PIX')
          .toString()
          .toUpperCase(),
      status: (json['status'] as String? ?? 'PAGO').toUpperCase(),
      dataPagamento:
          rawData != null ? DateTime.tryParse(rawData.toString()) : null,
      codigoTransacao: json['codigoTransacao'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    final refData = dataPagamento ?? DateTime.now();
    final dataLocalDate =
        '${refData.year.toString().padLeft(4, '0')}-${refData.month.toString().padLeft(2, '0')}-${refData.day.toString().padLeft(2, '0')}';

    return {
      'valorTotal': valor,
      'dataPagamento': dataLocalDate,
      'formaPagamento': metodoPagamento,
      'status': status,
      'idAgendamento': agendamentoId,
    };
  }

  Pagamento copyWith({
    int? id,
    int? agendamentoId,
    int? clienteId,
    double? valor,
    String? metodoPagamento,
    String? status,
    DateTime? dataPagamento,
    String? codigoTransacao,
  }) {
    return Pagamento(
      id: id ?? this.id,
      agendamentoId: agendamentoId ?? this.agendamentoId,
      clienteId: clienteId ?? this.clienteId,
      valor: valor ?? this.valor,
      metodoPagamento: metodoPagamento ?? this.metodoPagamento,
      status: status ?? this.status,
      dataPagamento: dataPagamento ?? this.dataPagamento,
      codigoTransacao: codigoTransacao ?? this.codigoTransacao,
    );
  }
}