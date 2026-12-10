
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const pink = Color(0xFFF4A8BB);
  static const darkPink = Color(0xFFB85C7A);
  static const background = Color(0xFFFFF5F7);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.local_florist_rounded, color: darkPink, size: 30),
            SizedBox(width: 8),
            Text(
              'Bloomy',
              style: TextStyle(
                color: darkPink,
                fontWeight: FontWeight.bold,
                fontSize: 25,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, '/cart'),
            icon: const Icon(
              Icons.shopping_bag_outlined,
              color: darkPink,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFFFE1E9),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bunga indah,',
                  style: TextStyle(fontSize: 25, color: darkPink),
                ),
                Text(
                  'untuk orang tersayang ♡',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: darkPink,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Temukan buket bunga spesial di Bloomy.',
                  style: TextStyle(color: Color(0xFF80616B)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          const Text(
            'Cari bunga favoritmu',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: InputDecoration(
              hintText: 'Cari nama bunga...',
              prefixIcon: const Icon(Icons.search, color: darkPink),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (value) {},
          ),
          const SizedBox(height: 26),
          const Text(
            'Koleksi Bloomy',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Lihat pilihan bunga yang cocok untuk setiap momen.',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.local_florist_rounded,
                  color: pink,
                  size: 55,
                ),
                SizedBox(height: 12),
                Text(
                  'Koleksi bunga menanti kamu',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: darkPink,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Hubungkan halaman ini ke product_service.dart '
                  'untuk menampilkan produk dari API Bloomy.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
