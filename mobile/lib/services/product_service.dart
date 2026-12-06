import 'dart:convert';
import 'package:http/http.dart' as http;

class ProductService {
  static const String baseUrl = 'https://bloomy-production.up.railway.app/api/v1';

  Future<List<dynamic>> getProducts() async {
    final response = await http
        .get(Uri.parse('$baseUrl/products'))
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal memuat produk (${response.statusCode})',
      );
    }

    final result = jsonDecode(response.body);

    if (result['success'] == true) {
      return result['data'] as List<dynamic>;
    }

    throw Exception('Data produk tidak berhasil dimuat');
  }
}

