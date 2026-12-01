class Barbeiro {
  final String id;
  final String nome;
  final String? especialidade;
  final String? fotoUrl;
  final bool ativo;
  final List<String> horariosDisponiveis; // ex: ["09:00", "10:00", "14:00"]

  Barbeiro({
    required this.id,
    required this.nome,
    this.especialidade,
    this.fotoUrl,
    this.ativo = true,
    this.horariosDisponiveis = const [],
  });

  factory Barbeiro.fromJson(Map<String, dynamic> json) {
    return Barbeiro(
      id: json['id'].toString(),
      nome: json['nome'] ?? '',
      especialidade: json['especialidade'],
      fotoUrl: json['fotoUrl'] ?? json['foto_url'],
      ativo: json['ativo'] ?? true,
      horariosDisponiveis: List<String>.from(json['horariosDisponiveis'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'especialidade': especialidade,
      'fotoUrl': fotoUrl,
      'ativo': ativo,
      'horariosDisponiveis': horariosDisponiveis,
    };
  }

  Barbeiro copyWith({
    String? id,
    String? nome,
    String? especialidade,
    String? fotoUrl,
    bool? ativo,
    List<String>? horariosDisponiveis,
  }) {
    return Barbeiro(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      especialidade: especialidade ?? this.especialidade,
      fotoUrl: fotoUrl ?? this.fotoUrl,
      ativo: ativo ?? this.ativo,
      horariosDisponiveis: horariosDisponiveis ?? this.horariosDisponiveis,
    );
  }
}