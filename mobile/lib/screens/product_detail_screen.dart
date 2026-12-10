
import 'package:flutter/material.dart';

class ProductDetailScreen extends StatelessWidget {
  final Map<String, dynamic> product;

  const ProductDetailScreen({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    const pink = Color(0xFFF4A8BB);
    const darkPink = Color(0xFFB85C7A);

    final name = (product['name'] ?? 'Buket Bunga').toString();
    final description =
        (product['description'] ?? 'Bunga cantik untuk momen spesial.')
            .toString();
    final imageUrl = (product['imageUrl'] ??
            product['image_url'] ??
            '')
        .toString();
    final price = double.tryParse(
          (product['price'] ?? 0).toString(),
        ) ??
        0;
    final stock = int.tryParse(
          (product['stock'] ?? 0).toString(),
        ) ??
        0;

    String rupiah(double value) {
      return 'Rp ${value.toStringAsFixed(0).replaceAllMapped(
            RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
            (match) => '${match[1]}.',
          )}';
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F7),
      appBar: AppBar(
        title: const Text('Detail Produk'),
        backgroundColor: const Color(0xFFFFF5F7),
        foregroundColor: darkPink,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: AspectRatio(
              aspectRatio: 1,
              child: imageUrl.isNotEmpty
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholder(),
                    )
                  : _placeholder(),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            name,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: darkPink,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            rupiah(price),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: darkPink,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              description,
              style: const TextStyle(fontSize: 15, height: 1.6),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              const Icon(Icons.inventory_2_outlined, color: darkPink),
              const SizedBox(width: 8),
              Text('Stok tersedia: $stock'),
            ],
          ),
          const SizedBox(height: 28),
          SizedBox(
            height: 54,
            child: ElevatedButton.icon(
              onPressed: stock > 0
                  ? () {
                      Navigator.pushNamed(
                        context,
                        '/cart',
                        arguments: product,
                      );
                    }
                  : null,
              icon: const Icon(Icons.shopping_bag_outlined),
              label: Text(stock > 0 ? 'Tambah ke Keranjang' : 'Stok Habis'),
              style: ElevatedButton.styleFrom(
                backgroundColor: pink,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey.shade300,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFFFFE1E9),
      child: const Center(
        child: Icon(
          Icons.local_florist_rounded,
          size: 100,
          color: Color(0xFFB85C7A),
        ),
      ),
    );
  }
}
