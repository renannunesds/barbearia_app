class Produto {
  final String id;
  final String nome;
  final String? descricao;
  final double preco;
  final int estoque;
  final String? imagemUrl;
  final bool ativo;

  Produto({
    required this.id,
    required this.nome,
    this.descricao,
    required this.preco,
    required this.estoque,
    this.imagemUrl,
    this.ativo = true,
  });

  factory Produto.fromJson(Map<String, dynamic> json) {
    return Produto(
      id: (json['id'] ?? json['idItem'] ?? json['idProduto'] ?? '').toString(),
      nome: json['nome'] ?? '',
      descricao: json['descricao'],
      preco: ((json['valor'] ?? json['preco'] ?? 0) as num).toDouble(),
      estoque:
          ((json['quantidadeEstoque'] ?? json['estoque'] ?? 0) as num).toInt(),
      imagemUrl: json['imagemUrl'] ?? json['imagem_url'],
      ativo: json['ativo'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nome': nome,
      'descricao': descricao ?? '',
      'valor': preco,
      'quantidadeEstoque': estoque,
    };
  }

  Produto copyWith({
    String? id,
    String? nome,
    String? descricao,
    double? preco,
    int? estoque,
    String? imagemUrl,
    bool? ativo,
  }) {
    return Produto(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      descricao: descricao ?? this.descricao,
      preco: preco ?? this.preco,
      estoque: estoque ?? this.estoque,
      imagemUrl: imagemUrl ?? this.imagemUrl,
      ativo: ativo ?? this.ativo,
    );
  }
}