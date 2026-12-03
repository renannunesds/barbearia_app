class Servico {
  final String id;
  final String nome;
  final String? descricao;
  final double preco;
  final int duracaoMinutos;
  final String? barbeiroId;
  final String? barbeiroNome;

  const Servico({
    required this.id,
    required this.nome,
    this.descricao,
    required this.preco,
    required this.duracaoMinutos,
    this.barbeiroId,
    this.barbeiroNome,
  });

  factory Servico.fromJson(Map<String, dynamic> json) {
    return Servico(
      id: (json['id'] ?? json['idItem'] ?? '').toString(),
      nome: json['nome'] ?? '',
      descricao: json['descricao'],
      preco: ((json['valor'] ?? json['preco'] ?? 0) as num).toDouble(),
      duracaoMinutos: (json['duracaoMinutos'] as num?)?.toInt() ?? 30,
      barbeiroId: (json['barbeiroId'] ?? json['barbeiro']?['id'])?.toString(),
      barbeiroNome:
          (json['barbeiroNome'] ?? json['nomeBarbeiro'] ?? json['barbeiro']?['nome'])
              ?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nome': nome,
      'descricao': descricao ?? '',
      'valor': preco,
      'duracaoMinutos': duracaoMinutos,
      if (barbeiroId != null) 'barbeiroId': barbeiroId,
    };
  }

  Servico copyWith({
    String? id,
    String? nome,
    String? descricao,
    double? preco,
    int? duracaoMinutos,
    String? barbeiroId,
    String? barbeiroNome,
  }) {
    return Servico(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      descricao: descricao ?? this.descricao,
      preco: preco ?? this.preco,
      duracaoMinutos: duracaoMinutos ?? this.duracaoMinutos,
      barbeiroId: barbeiroId ?? this.barbeiroId,
      barbeiroNome: barbeiroNome ?? this.barbeiroNome,
    );
  }
}