import 'dart:convert';
import 'package:http/http.dart' as http;

class OrderService {
  static const String baseUrl =
      'https://bloomy-production.up.railway.app/api/v1';

  Future<Map<String, dynamic>> createOrder({
    required String token,
    required int productId,
    required int quantity,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/orders'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'items': [
              {'productId': productId, 'quantity': quantity},
            ],
          }),
        )
        .timeout(const Duration(seconds: 15));

    final result = jsonDecode(response.body);

    if (response.statusCode == 201 && result['success'] == true) {
      return Map<String, dynamic>.from(result['data']);
    }

    throw Exception(result['message'] ?? 'Pesanan gagal dibuat');
  }

  Future<List<dynamic>> getOrders({required String token}) async {
    final response = await http
        .get(
          Uri.parse('$baseUrl/orders'),
          headers: {'Authorization': 'Bearer $token'},
        )
        .timeout(const Duration(seconds: 15));

    final result = jsonDecode(response.body);

    if (response.statusCode == 200 && result['success'] == true) {
      return result['data'] as List<dynamic>;
    }

    throw Exception(result['message'] ?? 'Gagal mengambil pesanan');
  }

  Future<Map<String, dynamic>> getOrderDetail({
    required String token,
    required int orderId,
  }) async {
    final response = await http
        .get(
          Uri.parse('$baseUrl/orders/$orderId'),
          headers: {'Authorization': 'Bearer $token'},
        )
        .timeout(const Duration(seconds: 15));

    final result = jsonDecode(response.body);

    if (response.statusCode == 200 && result['success'] == true) {
      return Map<String, dynamic>.from(result['data'] as Map);
    }

    throw Exception(result['message'] ?? 'Gagal mengambil detail pesanan');
  }

  Future<Map<String, dynamic>> createOrderFromCart({
    required String token,
    required List<Map<String, int>> items,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/orders'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'items': items
                .map(
                  (item) => {
                    'productId': item['productId'],
                    'quantity': item['quantity'],
                  },
                )
                .toList(),
          }),
        )
        .timeout(const Duration(seconds: 15));

    final result = jsonDecode(response.body);
    if (response.statusCode == 201 && result['success'] == true) {
      return Map<String, dynamic>.from(result['data']);
    }
    throw Exception(result['message'] ?? 'Pesanan gagal dibuat');
  }
}
