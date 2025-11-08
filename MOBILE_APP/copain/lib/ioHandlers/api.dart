import 'dart:convert';
import 'package:http/http.dart' as http;

class Api {
  final String baseUrl;
  final String token;

  Api({
    required this.baseUrl,
    required this.token,
  });

  /// Example: call a protected route
  Future<void> getProtectedData() async {
    final url = Uri.parse('$baseUrl/protected');

    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token', // or 'X-API-Key': token
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print('Success: ${data['message']}');
    } else {
      print('Error ${response.statusCode}: ${response.body}');
    }
  }

  /// Example: call a public route
  Future<void> getPublicMessage() async {
    final url = Uri.parse('$baseUrl/');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print('Public: ${data['message']}');
    } else {
      print('Failed to reach server: ${response.statusCode}');
    }
  }
}