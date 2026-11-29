class Usuario {
  final int? id;
  final String nome;
  final String email;
  final String telefone;
  final String? telefoneFormatado;
  final String? observacoes;
  final String? senha;
  final String perfil; // 'CLIENTE' ou 'BARBEIRO'

  Usuario({
    this.id,
    required this.nome,
    required this.email,
    required this.telefone,
    this.telefoneFormatado,
    this.observacoes,
    this.senha,
    this.perfil = 'CLIENTE',
  });

  factory Usuario.fromJson(Map<String, dynamic> json, {String perfil = 'CLIENTE'}) {
    return Usuario(
      id: json['id'] as int?,
      nome: json['nome'] ?? '',
      email: json['email'] ?? '',
      telefone: json['telefone'] ?? '',
      telefoneFormatado: json['telefoneFormatado'] as String?,
      observacoes: json['observacoes'] as String?,
      perfil: perfil,
    );
  }

  /// Payload compatível com ClienteRequestDTO e UsuarioRequestDTO
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'nome': nome,
      'email': email,
      'telefone': telefone,
      if (senha != null && senha!.isNotEmpty) 'senha': senha,
    };

    if (perfil == 'CLIENTE') {
      map['observacoes'] = observacoes ?? '';
    }

    return map;
  }

  Usuario copyWith({
    int? id,
    String? nome,
    String? email,
    String? telefone,
    String? telefoneFormatado,
    String? observacoes,
    String? senha,
    String? perfil,
  }) {
    return Usuario(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      email: email ?? this.email,
      telefone: telefone ?? this.telefone,
      telefoneFormatado: telefoneFormatado ?? this.telefoneFormatado,
      observacoes: observacoes ?? this.observacoes,
      senha: senha ?? this.senha,
      perfil: perfil ?? this.perfil,
    );
  }
}