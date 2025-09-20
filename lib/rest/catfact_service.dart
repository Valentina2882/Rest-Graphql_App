import 'dart:convert';
import 'package:http/http.dart' as http;

class CatFactService {
  static Future<String> fetchCatFact() async {
    final response = await http.get(Uri.parse('https://catfact.ninja/fact'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['fact'] ?? 'No se encontró dato.';
    } else {
      throw Exception('Error al obtener el dato de gato');
    }
  }
}
