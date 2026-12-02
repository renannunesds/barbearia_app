import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiClient {
  // No Emulador Android, 10.0.2.2 aponta para o localhost do seu PC.
  // No Chrome/Windows Desktop, usa localhost diretamente.
  static String get baseUrl {
    if (kIsWeb || defaultTargetPlatform == TargetPlatform.windows) {
      return 'http://localhost:8081';
    }
    return 'http://10.0.2.2:8081';
  }

  static Map<String, String> get headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Future<http.Response> get(String endpoint) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    return await http.get(uri, headers: headers);
  }

  Future<http.Response> post(String endpoint, Map<String, dynamic> body) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    return await http.post(uri, headers: headers, body: jsonEncode(body));
  }

  Future<http.Response> put(String endpoint, Map<String, dynamic> body) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    return await http.put(uri, headers: headers, body: jsonEncode(body));
  }

  Future<http.Response> patch(String endpoint) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    return await http.patch(uri, headers: headers);
  }

  Future<http.Response> delete(String endpoint) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    return await http.delete(uri, headers: headers);
  }

  /// Extrai a lista de itens de um PagedModel do Spring HATEOAS (_embedded)
  static List<dynamic> extractHateoasList(String responseBody) {
    final decoded = jsonDecode(responseBody);
    if (decoded is List) return decoded;
    if (decoded is Map<String, dynamic> && decoded.containsKey('_embedded')) {
      final embedded = decoded['_embedded'];
      if (embedded is! Map<String, dynamic>) {
        throw const FormatException('O campo _embedded deve ser um objeto JSON.');
      }
      if (embedded.isNotEmpty) {
        final items = embedded.values.first;
        if (items is List<dynamic>) return items;
        throw const FormatException('A coleção _embedded deve conter uma lista.');
      }
      return const [];
    }
    throw const FormatException('A resposta da API não contém uma lista de itens.');
  }

  /// Decodifica um objeto único (EntityModel) ignorando o nó _links
  static Map<String, dynamic> decodeObject(String responseBody) {
    final decoded = jsonDecode(responseBody);
    if (decoded is Map<String, dynamic>) return decoded;
    throw const FormatException('A resposta da API não contém um objeto JSON.');
  }
}