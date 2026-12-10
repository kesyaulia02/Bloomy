
import 'package:flutter/material.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  static const pink = Color(0xFFF4A8BB);
  static const darkPink = Color(0xFFB85C7A);
  static const background = Color(0xFFFFF5F7);

  final List<Map<String, dynamic>> items = [];

  String rupiah(num value) {
    return 'Rp ${value.toInt().toString().replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]}.',
        )}';
  }

  int get total => items.fold<int>(
        0,
        (sum, item) =>
            sum +
            ((num.tryParse(item['price'].toString()) ?? 0) *
                    (item['quantity'] as int? ?? 1))
                .toInt(),
      );

  void changeQuantity(int index, int amount) {
    setState(() {
      final quantity = (items[index]['quantity'] as int? ?? 1) + amount;
      if (quantity <= 0) {
        items.removeAt(index);
      } else {
        items[index]['quantity'] = quantity;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('Keranjang Saya'),
        backgroundColor: background,
        foregroundColor: darkPink,
        elevation: 0,
      ),
      body: items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.shopping_bag_outlined,
                      size: 90,
                      color: pink,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Keranjang masih kosong',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: darkPink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Yuk, temukan bunga favoritmu di Bloomy.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: pink,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Jelajahi Bunga'),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final price =
                    num.tryParse(item['price'].toString()) ?? 0;
                final quantity = item['quantity'] as int? ?? 1;
                final image =
                    (item['imageUrl'] ?? item['image_url'] ?? '').toString();

                return Card(
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 14),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: 82,
                            height: 82,
                            child: image.isNotEmpty
                                ? Image.network(
                                    image,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        _flowerIcon(),
                                  )
                                : _flowerIcon(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                (item['name'] ?? 'Buket Bunga').toString(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                rupiah(price),
                                style: const TextStyle(
                                  color: darkPink,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    onPressed: () =>
                                        changeQuantity(index, -1),
                                    icon: const Icon(
                                      Icons.remove_circle_outline,
                                      color: darkPink,
                                    ),
                                  ),
                                  Text('$quantity'),
                                  IconButton(
                                    onPressed: () =>
                                        changeQuantity(index, 1),
                                    icon: const Icon(
                                      Icons.add_circle_outline,
                                      color: darkPink,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: items.isEmpty
          ? null
          : Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(color: Colors.white),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total'),
                        Text(
                          rupiah(total),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: darkPink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/checkout'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: pink,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Lanjut ke Checkout'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _flowerIcon() {
    return Container(
      color: const Color(0xFFFFE1E9),
      child: const Icon(
        Icons.local_florist_rounded,
        size: 38,
        color: darkPink,
      ),
    );
  }
}
