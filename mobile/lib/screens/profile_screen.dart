
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const Color pink = Color(0xFFF4A8BB);
  static const Color palePink = Color(0xFFFFF5F7);
  static const Color darkPink = Color(0xFFB85C7A);
  static const Color textColor = Color(0xFF382830);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: palePink,
      appBar: AppBar(
        backgroundColor: palePink,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Profil Saya',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 108,
              height: 108,
              decoration: BoxDecoration(
                color: pink.withValues(alpha: 0.35),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_rounded,
                size: 62,
                color: darkPink,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Pengguna Bloomy',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Selamat datang di Bloomy',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 28),
            _profileMenu(
              icon: Icons.person_outline_rounded,
              title: 'Informasi Akun',
              subtitle: 'Lihat informasi profil',
              onTap: () {
                _showMessage(context, 'Informasi akun');
              },
            ),
            _profileMenu(
              icon: Icons.receipt_long_outlined,
              title: 'Pesanan Saya',
              subtitle: 'Lihat riwayat pesanan bunga',
              onTap: () {
                Navigator.pushNamed(context, '/orders');
              },
            ),
            _profileMenu(
              icon: Icons.favorite_border_rounded,
              title: 'Favorit',
              subtitle: 'Produk bunga yang disukai',
              onTap: () {
                Navigator.pushNamed(context, '/favorites');
              },
            ),
            _profileMenu(
              icon: Icons.location_on_outlined,
              title: 'Alamat Pengiriman',
              subtitle: 'Informasi alamat pengiriman',
              onTap: () {
                _showMessage(context, 'Alamat pengiriman');
              },
            ),
            _profileMenu(
              icon: Icons.help_outline_rounded,
              title: 'Bantuan',
              subtitle: 'Informasi bantuan Bloomy',
              onTap: () {
                _showMessage(context, 'Bantuan Bloomy');
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      backgroundColor: Colors.white,
                      title: const Text('Keluar dari Bloomy?'),
                      content: const Text(
                        'Apakah kamu yakin ingin keluar dari akun?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(dialogContext);
                          },
                          child: const Text(
                            'Batal',
                            style: TextStyle(color: darkPink),
                          ),
                        ),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: darkPink,
                          ),
                          onPressed: () {
                            Navigator.pop(dialogContext);
                            Navigator.pushNamedAndRemoveUntil(
                              context,
                              '/login',
                              (route) => false,
                            );
                          },
                          child: const Text('Keluar'),
                        ),
                      ],
                    ),
                  );
                },
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Keluar dari Akun'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: darkPink,
                  side: const BorderSide(color: pink),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'Bloomy • Temukan bunga untuk setiap momen',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.black45,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _profileMenu({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: pink.withValues(alpha: 0.13),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 7,
        ),
        leading: Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            color: palePink,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: darkPink),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: textColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12),
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: darkPink,
        ),
        onTap: onTap,
      ),
    );
  }

  void _showMessage(BuildContext context, String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$title belum dihubungkan ke layanan akun.')),
    );
  }
}
