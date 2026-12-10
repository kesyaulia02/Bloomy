
import 'package:flutter/material.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const pink = Color(0xFFF4A8BB);
  static const darkPink = Color(0xFFB85C7A);

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  String paymentMethod = 'transfer_bank';
  bool processing = false;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F7),
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: const Color(0xFFFFF5F7),
        foregroundColor: darkPink,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Informasi Penerima',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 18),
          _input(nameController, 'Nama penerima', Icons.person_outline),
          const SizedBox(height: 14),
          _input(
            phoneController,
            'Nomor telepon',
            Icons.phone_outlined,
            type: TextInputType.phone,
          ),
          const SizedBox(height: 14),
          _input(
            addressController,
            'Alamat lengkap',
            Icons.location_on_outlined,
            maxLines: 3,
          ),
          const SizedBox(height: 28),
          const Text(
            'Metode Pembayaran',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _paymentOption(
            'transfer_bank',
            'Transfer Bank',
            Icons.account_balance_outlined,
          ),
          _paymentOption(
            'e_wallet',
            'E-Wallet',
            Icons.account_balance_wallet_outlined,
          ),
          _paymentOption(
            'cod',
            'Bayar di Tempat (COD)',
            Icons.local_shipping_outlined,
          ),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'Pastikan alamat dan informasi penerima sudah benar '
              'sebelum membuat pesanan.',
              style: TextStyle(height: 1.5),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: processing ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: pink,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: processing
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'Buat Pesanan',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _input(
    TextEditingController controller,
    String hint,
    IconData icon, {
    TextInputType type = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: type,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: darkPink),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _paymentOption(String value, String label, IconData icon) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      child: RadioListTile<String>(
        value: value,
        groupValue: paymentMethod,
        activeColor: darkPink,
        onChanged: (value) {
          if (value != null) {
            setState(() => paymentMethod = value);
          }
        },
        secondary: Icon(icon, color: darkPink),
        title: Text(label),
      ),
    );
  }

  void _submit() {
    if (nameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lengkapi informasi penerima terlebih dahulu.'),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Form checkout siap dihubungkan ke order_service.dart '
          'dan payment_service.dart.',
        ),
      ),
    );
  }
}
