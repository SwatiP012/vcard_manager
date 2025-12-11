import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class ApiClient {
  Future<http.Response> get(String endpoint) async {
    return await http.get(
      Uri.parse("${ApiConfig.baseUrl}$endpoint"),
      headers: {
        "Authorization": "Bearer ${ApiConfig.apiKey}",
        "Content-Type": "application/json",
      },
    );
  }

  Future<http.Response> post(String endpoint, Map<String, dynamic> data) async {
    return await http.post(
      Uri.parse("${ApiConfig.baseUrl}$endpoint"),
      headers: {
        "Authorization": "Bearer ${ApiConfig.apiKey}",
        "Content-Type": "application/json",
      },
      body: jsonEncode(data),
    );
  }

  Future<http.Response> delete(String endpoint) async {
    return await http.delete(
      Uri.parse("${ApiConfig.baseUrl}$endpoint"),
      headers: {
        "Authorization": "Bearer ${ApiConfig.apiKey}",
        "Content-Type": "application/json",
      },
    );
  }
}
