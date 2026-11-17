import 'barbeiro.dart';
import 'servico.dart';

class Agendamento {
  final int? id;
  final String nomeCliente;
  final Barbeiro barbeiro;
  final Servico servico;
  final DateTime dataHora;

  const Agendamento({
    this.id,
    required this.nomeCliente,
    required this.barbeiro,
    required this.servico,
    required this.dataHora,
  });

  factory Agendamento.fromJson(Map<String, dynamic> json) {
    return Agendamento(
      id: json['id'],
      nomeCliente: json['nomeCliente'],
      barbeiro: Barbeiro.fromJson(json['barbeiro']),
      servico: Servico.fromJson(json['servico']),
      dataHora: DateTime.parse(json['dataHora']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'nomeCliente': nomeCliente,
      'barbeiro': {'id': barbeiro.id},
      'servico': {'id': servico.id},
      'dataHora': dataHora.toIso8601String(),
    };
  }
}