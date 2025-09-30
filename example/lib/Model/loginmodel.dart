import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:rfid_c72_plugin_example/API/ApiRoute.dart';

Future<bool> loginUser(String username, String password) async {
  final url = Uri.parse('$baseUrl/api/loin');
  final response = await http.post(
    url,
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'username': username, 'password': password}),
  );
  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);

    if (data['status'] == 'success') {
      return true;
    } else {
      return false;
    }
  } else {
    throw Exception('Login failed');
  }
}
