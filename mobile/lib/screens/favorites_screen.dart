
import 'package:flutter/material.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  static const pink = Color(0xFFF4A8BB);
  static const darkPink = Color(0xFFB85C7A);

  // Daftar favorit sementara selama halaman terbuka.
  final List<Map<String, dynamic>> favorites = [];

  String rupiah(dynamic value) {
    final price = num.tryParse(value.toString()) ?? 0;
    return 'Rp ${price.toInt().toString().replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]}.',
        )}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F7),
      appBar: AppBar(
        title: const Text('Favorit Saya'),
        backgroundColor: const Color(0xFFFFF5F7),
        foregroundColor: darkPink,
        elevation: 0,
      ),
      body: favorites.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.favorite_border_rounded,
                      size: 90,
                      color: pink,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Belum Ada Favorit',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: darkPink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Simpan bunga yang kamu suka agar mudah '
                      'ditemukan kembali.',
                      textAlign: TextAlign.center,
                      style: TextStyle(height: 1.5),
                    ),
                    const SizedBox(height: 22),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: pink,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Cari Bunga'),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final product = favorites[index];
                final image = (product['imageUrl'] ??
                        product['image_url'] ??
                        '')
                    .toString();

                return Card(
                  color: Colors.white,
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 60,
                        height: 60,
                        child: image.isEmpty
                            ? const Icon(
                                Icons.local_florist,
                                color: pink,
                                size: 40,
                              )
                            : Image.network(
                                image,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.local_florist,
                                  color: pink,
                                ),
                              ),
                      ),
                    ),
                    title: Text(
                      (product['name'] ?? 'Buket Bunga').toString(),
                    ),
                    subtitle: Text(rupiah(product['price'] ?? 0)),
                    trailing: IconButton(
                      onPressed: () {
                        setState(() => favorites.removeAt(index));
                      },
                      icon: const Icon(
                        Icons.favorite,
                        color: darkPink,
                      ),
                    ),
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/product-detail',
                        arguments: product,
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
