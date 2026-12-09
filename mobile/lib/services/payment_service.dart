
import 'dart:convert';
import 'package:http/http.dart' as http;

class PaymentService {
  static const String baseUrl =
      'https://bloomy-production.up.railway.app/api/v1';

  Future<Map<String, dynamic>> createPayment({
    required String token,
    required int orderId,
    required String method,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/payments'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'orderId': orderId,
            'method': method,
          }),
        )
        .timeout(const Duration(seconds: 15));

    final result = jsonDecode(response.body);

    if (response.statusCode == 201 && result['success'] == true) {
      return Map<String, dynamic>.from(result['data']);
    }

    throw Exception(
      result['message'] ?? 'Pembayaran gagal dibuat',
    );
  }

  Future<List<dynamic>> getPayments({
    required String token,
  }) async {
    final response = await http
        .get(
          Uri.parse('$baseUrl/payments'),
          headers: {
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 15));

    final result = jsonDecode(response.body);

    if (response.statusCode == 200 && result['success'] == true) {
      return result['data'] as List<dynamic>;
    }

    throw Exception(
      result['message'] ?? 'Gagal mengambil pembayaran',
    );
  }
}
