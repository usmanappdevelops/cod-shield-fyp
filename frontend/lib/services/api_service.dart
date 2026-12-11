import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/order_model.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000';
  static const String apiKey = String.fromEnvironment(
    'API_ACCESS_KEY',
    defaultValue: 'codshield_secret_key_2026',
  );

  static Future<RiskPredictionResponse> predictOrderRisk(OrderRequest order) async {
    final url = Uri.parse('$baseUrl/predict-risk');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'X-API-Key': apiKey,
      },
      body: jsonEncode(order.toJson()),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      return RiskPredictionResponse.fromJson(data);
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized (401): Invalid or missing X-API-Key.');
    } else {
      throw Exception('Server Error (${response.statusCode}): ${response.body}');
    }
  }
}
