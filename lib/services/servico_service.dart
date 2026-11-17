import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/servico.dart';

class ServicoService {
  final String baseUrl = 'http://10.0.2.2:8080/api/servicos';

  Future<List<Servico>> listarTodos() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final List<dynamic> dados = jsonDecode(utf8.decode(response.bodyBytes));
      return dados.map((json) => Servico.fromJson(json)).toList();
    } else {
      throw Exception('Erro ao buscar serviços');
    }
  }
}