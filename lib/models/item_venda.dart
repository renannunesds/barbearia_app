class ItemVenda {
  final int? id;
  final int idItem;
  final String? nomeItem;
  final int quantidade;
  final double? valorUnitario;
  final double? subtotal;

  ItemVenda({
    this.id,
    required this.idItem,
    this.nomeItem,
    required this.quantidade,
    this.valorUnitario,
    this.subtotal,
  });

  factory ItemVenda.fromJson(Map<String, dynamic> json) {
    final item = json['item'] as Map<String, dynamic>?;
    return ItemVenda(
      id: json['idItemVenda'] ?? json['id'],
      idItem: json['idItem'] ?? item?['idItem'] ?? 0,
      nomeItem: json['nomeItem'] ?? item?['nome'],
      quantidade: json['quantidade'] ?? 0,
      valorUnitario: (json['valorUnitario'] as num?)?.toDouble(),
      subtotal: (json['subtotal'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idItem': idItem,
      'quantidade': quantidade,
    };
  }
}