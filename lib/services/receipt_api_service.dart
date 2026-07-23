import 'dart:convert';

import 'package:http/http.dart' as http;

class ReceiptApiService {
  // Your Flask Backend URL
  static const String baseUrl = 'http://10.225.192.153:5000';

  Future<Map<String, dynamic>> parseReceipt(String imageUrl) async {
    final response = await http.post(
      Uri.parse('$baseUrl/parse_receipt'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'image_url': imageUrl}),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Backend error (${response.statusCode}): ${response.body}',
      );
    }

    final data = jsonDecode(response.body);

    if (data['success'] != true) {
      throw Exception(data['error'] ?? 'Unknown backend error');
    }

    return Map<String, dynamic>.from(data['receipt_data']);
  }
}
