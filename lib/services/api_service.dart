import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const baseUrl = "http://10.0.2.2:3000"; // For emulator

  static Future<List> getDestinations() async {
    final res = await http.get(Uri.parse("$baseUrl/destinations"));
    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }
    return [];
  }
}
