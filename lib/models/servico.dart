class Servico {
  final String id;
  final String nome;
  final double preco;
  final int duracaoMinutos;

  const Servico({
    required this.id,
    required this.nome,
    required this.preco,
    required this.duracaoMinutos,
  });

  factory Servico.fromJson(Map<String, dynamic> json) {
    return Servico(
      id: json['id'].toString(),
      nome: json['nome'] ?? '',
      preco: (json['preco'] as num?)?.toDouble() ?? 0,
      duracaoMinutos: (json['duracaoMinutos'] as num?)?.toInt() ?? 30,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': int.tryParse(id) ?? id,
      'nome': nome,
      'preco': preco,
      'duracaoMinutos': duracaoMinutos,
    };
  }

  Servico copyWith({
    String? id,
    String? nome,
    double? preco,
    int? duracaoMinutos,
  }) {
    return Servico(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      preco: preco ?? this.preco,
      duracaoMinutos: duracaoMinutos ?? this.duracaoMinutos,
    );
  }
}