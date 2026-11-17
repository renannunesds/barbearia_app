class Barbeiro {
  final int? id;
  final String nome;
  final String especialidade;

  const Barbeiro({
    this.id,
    required this.nome,
    required this.especialidade,
  });

  factory Barbeiro.fromJson(Map<String, dynamic> json) {
    return Barbeiro(
      id: json['id'],
      nome: json['nome'],
      especialidade: json['especialidade'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'nome': nome,
      'especialidade': especialidade,
    };
  }
}