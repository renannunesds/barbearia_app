import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/item_venda.dart';

class VendaService {
  final String baseUrl = 'http://localhost:8081';

  Future<List<ItemVenda>> listarItensVenda() async {
    final response = await http.get(Uri.parse('$baseUrl/itens-venda'));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));

      List<dynamic> lista = [];
      if (decoded is List) {
        lista = decoded;
      } else if (decoded is Map && decoded.containsKey('_embedded')) {
        final embedded = decoded['_embedded'] as Map<String, dynamic>;
        if (embedded.values.isNotEmpty && embedded.values.first is List) {
          lista = embedded.values.first as List<dynamic>;
        }
      }

      return lista.map((e) => ItemVenda.fromJson(e)).toList();
    } else {
      throw Exception('Erro ao listar vendas: ${response.statusCode}');
    }
  }

  Future<ItemVenda> registrarVenda(int idItem, int quantidade) async {
    final response = await http.post(
      Uri.parse('$baseUrl/itens-venda'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'idItem': idItem,
        'quantidade': quantidade,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      return ItemVenda.fromJson(decoded);
    } else {
      throw Exception('Erro ao registrar venda: ${response.body}');
    }
  }

  Future<void> excluirVenda(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/itens-venda/$id'));
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Erro ao excluir venda: ${response.statusCode}');
    }
  }
}