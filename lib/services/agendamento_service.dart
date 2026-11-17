import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/agendamento.dart';

class AgendamentoService {
  final String baseUrl = 'http://10.0.2.2:8080/api/agendamentos';

  Future<List<Agendamento>> listarTodos() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final List<dynamic> dados = jsonDecode(utf8.decode(response.bodyBytes));
      return dados.map((json) => Agendamento.fromJson(json)).toList();
    } else {
      throw Exception('Erro ao buscar agendamentos');
    }
  }

  Future<void> criar(Agendamento agendamento) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(agendamento.toJson()),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Erro ao salvar agendamento');
    }
  }

  Future<void> cancelar(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));

    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception('Erro ao cancelar agendamento');
    }
  }
}