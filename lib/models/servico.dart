class Servico {
  final int? id;
  final String nome;
  final String descricao;
  final double preco;

  const Servico({
    this.id,
    required this.nome,
    required this.descricao,
    required this.preco,
  });

  factory Servico.fromJson(Map<String, dynamic> json) {
    return Servico(
      id: json['id'],
      nome: json['nome'],
      descricao: json['descricao'] ?? '',
      preco: (json['preco'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'nome': nome,
      'descricao': descricao,
      'preco': preco,
    };
  }
}