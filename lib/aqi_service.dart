import 'dart:convert';
import 'package:http/http.dart' as http;

class AqiService {
  AqiService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  Future<Map<String, dynamic>> fetchHere(String token) async {
    final uri = Uri.parse('https://api.waqi.info/feed/here/?token=$token');
    final res = await _client.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Network error: ${res.statusCode}');
    }
    final body = json.decode(res.body) as Map<String, dynamic>;
    if (body['status'] != 'ok') {
      throw Exception('API error: ${body['status']}');
    }
    return body['data'] as Map<String, dynamic>;
  }
}
