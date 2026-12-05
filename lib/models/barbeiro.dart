// os atributos do barbeiro
class Barbeiro {
  final String id;
  final String nome;
  final String? email;
  final String? telefone;
  final String? especialidade;
  final String? fotoUrl;
  final List<String> servicos;
  final bool ativo;
  final List<String> horariosDisponiveis;

  // construtor
  Barbeiro({
    required this.id,
    required this.nome,
    this.email,
    this.telefone,
    this.especialidade,
    this.fotoUrl,
    this.servicos = const [],
    this.ativo = true,
    this.horariosDisponiveis = const [],
  });

  //Os tradutores
  factory Barbeiro.fromJson(Map<String, dynamic> json) {
    return Barbeiro(
      id: json['id'].toString(),
      nome: json['nome'] ?? '',
      email: json['email']?.toString(),
      telefone: json['telefone']?.toString(),
      especialidade: json['especialidade'],
      fotoUrl: json['fotoUrl'] ?? json['foto_url'],
      servicos: List<String>.from(json['servicos'] ?? []),
      ativo: json['ativo'] ?? true,
      horariosDisponiveis: List<String>.from(json['horariosDisponiveis'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'email': email,
      'telefone': telefone,
      'especialidade': especialidade,
      'fotoUrl': fotoUrl,
      'servicos': servicos,
      'ativo': ativo,
      'horariosDisponiveis': horariosDisponiveis,
    };
  }

  //clonador para edições
  Barbeiro copyWith({
    String? id,
    String? nome,
    String? email,
    String? telefone,
    String? especialidade,
    String? fotoUrl,
    List<String>? servicos,
    bool? ativo,
    List<String>? horariosDisponiveis,
  }) {
    return Barbeiro(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      email: email ?? this.email,
      telefone: telefone ?? this.telefone,
      especialidade: especialidade ?? this.especialidade,
      fotoUrl: fotoUrl ?? this.fotoUrl,
      servicos: servicos ?? this.servicos,
      ativo: ativo ?? this.ativo,
      horariosDisponiveis: horariosDisponiveis ?? this.horariosDisponiveis,
    );
  }
}
