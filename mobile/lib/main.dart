import 'package:flutter/material.dart';
import 'services/product_service.dart';
import 'services/auth_service.dart';
import 'services/order_service.dart';
import 'services/payment_service.dart';

void main() {
  runApp(const BloomyApp());
}

const pink = Color(0xFFF4A8BB);
const palePink = Color(0xFFFFF5F7);
const darkPink = Color(0xFFB85C7A);
const textColor = Color(0xFF382A30);

String rupiah(dynamic value) {
  final amount = num.tryParse(value.toString()) ?? 0;
  return 'Rp ${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.')}';
}

class BloomyApp extends StatelessWidget {
  const BloomyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bloomy - Toko Bunga',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: palePink,
        colorScheme: ColorScheme.fromSeed(seedColor: pink),
        appBarTheme: const AppBarTheme(
          backgroundColor: palePink,
          foregroundColor: textColor,
          elevation: 0,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: darkPink,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),
      home: const BloomyHome(),
    );
  }
}

class BloomyHome extends StatefulWidget {
  const BloomyHome({super.key});

  @override
  State<BloomyHome> createState() => _BloomyHomeState();
}

class _BloomyHomeState extends State<BloomyHome> {
  final ProductService productService = ProductService();
  final AuthService authService = AuthService();
  final OrderService orderService = OrderService();

  final TextEditingController searchController = TextEditingController();

  late Future<List<dynamic>> productsFuture;
  String searchQuery = '';
  String selectedCategory = 'Semua';
  bool showAllProducts = false;
  int selectedTab = 0;
  final Set<int> favorites = {};

  // Keranjang belanja: ID produk -> jumlah
  final Map<int, int> cart = {};

  String? token;
  Map<String, dynamic>? currentUser;
  List<dynamic> orders = [];
  bool loadingOrders = false;

  @override
  void initState() {
    super.initState();
    productsFuture = productService.getProducts();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void reloadProducts() {
    setState(() {
      productsFuture = productService.getProducts();
    });
  }

  void addToCart(int productId, int quantity, int stock) {
    if (quantity <= 0 || quantity > stock) return;

    final currentQuantity = cart[productId] ?? 0;

    if (currentQuantity + quantity > stock) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jumlah melebihi stok yang tersedia.')),
      );
      return;
    }

    setState(() {
      cart[productId] = currentQuantity + quantity;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Produk ditambahkan ke keranjang.')),
    );
  }

  Future<void> loadOrders() async {
    if (token == null) return;

    setState(() => loadingOrders = true);

    try {
      final result = await orderService.getOrders(token: token!);
      if (!mounted) return;

      setState(() {
        orders = result;
        loadingOrders = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => loadingOrders = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memuat pesanan: ${e.toString().replaceFirst('Exception: ', '')}',
          ),
        ),
      );
    }
  }

  Future<void> showAuthDialog({bool register = false}) async {
    final formKey = GlobalKey<FormState>();
    final usernameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    bool isRegister = register;
    bool busy = false;
    bool obscurePassword = true;
    String? errorMessage;

    try {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return PopScope(
            canPop: token != null,
            child: StatefulBuilder(
              builder: (context, setDialogState) {
                Future<void> submit() async {
                  if (!formKey.currentState!.validate()) return;

                  final messenger = ScaffoldMessenger.of(this.context);

                  setDialogState(() {
                    busy = true;
                    errorMessage = null;
                  });

                  try {
                    if (isRegister) {
                      await authService.register(
                        username: usernameController.text,
                        email: emailController.text,
                        password: passwordController.text,
                      );

                      setDialogState(() {
                        isRegister = false;
                        busy = false;
                        errorMessage = 'Registrasi berhasil. Silakan login.';
                        passwordController.clear();
                      });
                      return;
                    }

                    final result = await authService.login(
                      email: emailController.text,
                      password: passwordController.text,
                    );

                    final userData = Map<String, dynamic>.from(
                      result['user'] as Map,
                    );
                    final newToken = result['token']?.toString();

                    if (newToken == null || newToken.isEmpty) {
                      throw Exception('Token login tidak ditemukan.');
                    }

                    if (userData['role']?.toString() != 'user') {
                      throw Exception('Gunakan akun pembeli dengan role user.');
                    }

                    if (!mounted) return;

                    setState(() {
                      token = newToken;
                      currentUser = userData;
                    });

                    Navigator.of(dialogContext).pop();

                    await loadOrders();

                    if (!mounted) return;

                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Login berhasil. Selamat datang di Bloomy!',
                        ),
                      ),
                    );
                  } catch (e) {
                    setDialogState(() {
                      errorMessage = e.toString().replaceFirst(
                        'Exception: ',
                        '',
                      );
                      busy = false;
                    });
                  }
                }

                return AlertDialog(
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  title: Text(
                    isRegister ? 'Buat Akun Bloomy' : 'Login Bloomy',
                    style: const TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  content: SizedBox(
                    width: 380,
                    child: SingleChildScrollView(
                      child: Form(
                        key: formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isRegister) ...[
                              TextFormField(
                                controller: usernameController,
                                decoration: const InputDecoration(
                                  labelText: 'Username',
                                  prefixIcon: Icon(Icons.person_outline),
                                ),
                                validator: (value) =>
                                    value == null || value.trim().isEmpty
                                    ? 'Username wajib diisi'
                                    : null,
                              ),
                              const SizedBox(height: 12),
                            ],
                            TextFormField(
                              controller: emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                              validator: (value) {
                                if (value == null ||
                                    !RegExp(
                                      r'^[^@]+@[^@]+\.[^@]+$',
                                    ).hasMatch(value.trim())) {
                                  return 'Masukkan email yang valid';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: passwordController,
                              obscureText: obscurePassword,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    setDialogState(() {
                                      obscurePassword = !obscurePassword;
                                    });
                                  },
                                  icon: Icon(
                                    obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.length < 6) {
                                  return 'Password minimal 6 karakter';
                                }
                                return null;
                              },
                            ),
                            if (errorMessage != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                errorMessage!,
                                style: const TextStyle(color: darkPink),
                              ),
                            ],
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                onPressed: busy ? null : submit,
                                child: busy
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(isRegister ? 'Daftar' : 'Login'),
                              ),
                            ),
                            TextButton(
                              onPressed: busy
                                  ? null
                                  : () {
                                      setDialogState(() {
                                        isRegister = !isRegister;
                                        errorMessage = null;
                                      });
                                    },
                              child: Text(
                                isRegister
                                    ? 'Sudah punya akun? Login'
                                    : 'Belum punya akun? Daftar',
                                style: const TextStyle(color: darkPink),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  actions: [
                    if (token != null)
                      TextButton(
                        onPressed: busy
                            ? null
                            : () => Navigator.of(dialogContext).pop(),
                        child: const Text(
                          'Tutup',
                          style: TextStyle(color: darkPink),
                        ),
                      ),
                  ],
                );
              },
            ),
          );
        },
      );
    } finally {
      usernameController.dispose();
      emailController.dispose();
      passwordController.dispose();
    }
  }

  void showCart() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final items = cart.entries.toList();

            return Padding(
              padding: const EdgeInsets.all(20),
              child: FutureBuilder<List<dynamic>>(
                future: productsFuture,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final products = snapshot.data!;
                  final cartProducts = items
                      .map((entry) {
                        final matches = products.where(
                          (p) => p['id'].toString() == entry.key.toString(),
                        );
                        return matches.isEmpty
                            ? null
                            : {
                                'product': matches.first,
                                'quantity': entry.value,
                                'id': entry.key,
                              };
                      })
                      .where((item) => item != null)
                      .toList();

                  double total = 0;
                  for (final item in cartProducts) {
                    total +=
                        (double.tryParse(
                              item!['product']['price'].toString(),
                            ) ??
                            0) *
                        (item['quantity'] as int);
                  }

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Keranjang Belanja',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: darkPink,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (cartProducts.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: Text('Keranjang masih kosong.')),
                        )
                      else
                        ...cartProducts.map((item) {
                          final product = item!['product'];
                          final id = item['id'] as int;
                          final quantity = item['quantity'] as int;
                          final price =
                              double.tryParse(product['price'].toString()) ?? 0;

                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              (product['name'] ?? 'Produk').toString(),
                            ),
                            subtitle: Text(
                              'Rp ${price.toStringAsFixed(0)} x $quantity',
                            ),
                            leading: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: SizedBox(
                                    width: 54,
                                    height: 54,
                                    child: (product['imageUrl'] ?? '').toString().isNotEmpty
                                        ? Image.network(
                                            product['imageUrl'].toString(),
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) => const ColoredBox(
                                              color: palePink,
                                              child: Icon(Icons.local_florist, color: darkPink),
                                            ),
                                          )
                                        : const ColoredBox(
                                            color: palePink,
                                            child: Icon(Icons.local_florist, color: darkPink),
                                          ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Kurangi jumlah',
                                  icon: const Icon(Icons.remove_circle_outline, color: darkPink),
                                  onPressed: () {
                                    setState(() {
                                      if (quantity <= 1) {
                                        cart.remove(id);
                                      } else {
                                        cart[id] = quantity - 1;
                                      }
                                    });
                                    setSheetState(() {});
                                  },
                                ),
                              ],
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: darkPink,
                              ),
                              onPressed: () {
                                setState(() => cart.remove(id));
                                setSheetState(() {});
                              },
                            ),
                          );
                        }),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Rp ${total.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: darkPink,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: cartProducts.isEmpty
                              ? null
                              : () async {
                                  if (token == null) {
                                    Navigator.pop(sheetContext);
                                    await showAuthDialog();
                                    return;
                                  }

                                  final orderItems = cartProducts.map((item) {
                                    return <String, int>{
                                      'productId': item!['id'] as int,
                                      'quantity': item['quantity'] as int,
                                    };
                                  }).toList();

                                  Navigator.pop(sheetContext);

                                  try {
                                    final order = await orderService
                                        .createOrderFromCart(
                                          token: token!,
                                          items: orderItems,
                                        );

                                    if (!mounted) return;

                                    final orderId = int.tryParse(
                                      (order['orderId'] ?? order['id'] ?? '')
                                          .toString(),
                                    );

                                    if (orderId == null) {
                                      await loadOrders();
                                      reloadProducts();
                                      ScaffoldMessenger.of(
                                        this.context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Pesanan dibuat, tetapi ID tidak ditemukan.',
                                          ),
                                        ),
                                      );
                                      return;
                                    }

                                    String selectedMethod = 'transfer_bank';
                                    final method = await showDialog<String>(
                                      context: this.context,
                                      barrierDismissible: false,
                                      builder: (paymentContext) {
                                        return StatefulBuilder(
                                          builder: (paymentContext, setPaymentState) {
                                            return AlertDialog(
                                              backgroundColor: Colors.white,
                                              title: const Text(
                                                'Pilih Pembayaran',
                                              ),
                                              content: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  RadioListTile<String>(
                                                    value: 'transfer_bank',
                                                    groupValue: selectedMethod,
                                                    title: const Text(
                                                      'Transfer Bank',
                                                    ),
                                                    onChanged: (value) {
                                                      if (value != null) {
                                                        setPaymentState(
                                                          () => selectedMethod =
                                                              value,
                                                        );
                                                      }
                                                    },
                                                  ),
                                                  RadioListTile<String>(
                                                    value: 'e_wallet',
                                                    groupValue: selectedMethod,
                                                    title: const Text(
                                                      'E-Wallet',
                                                    ),
                                                    onChanged: (value) {
                                                      if (value != null) {
                                                        setPaymentState(
                                                          () => selectedMethod =
                                                              value,
                                                        );
                                                      }
                                                    },
                                                  ),
                                                  RadioListTile<String>(
                                                    value: 'cod',
                                                    groupValue: selectedMethod,
                                                    title: const Text(
                                                      'Bayar di Tempat (COD)',
                                                    ),
                                                    onChanged: (value) {
                                                      if (value != null) {
                                                        setPaymentState(
                                                          () => selectedMethod =
                                                              value,
                                                        );
                                                      }
                                                    },
                                                  ),
                                                ],
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                        paymentContext,
                                                        null,
                                                      ),
                                                  child: const Text('Nanti'),
                                                ),
                                                FilledButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                        paymentContext,
                                                        selectedMethod,
                                                      ),
                                                  child: const Text(
                                                    'Buat Pembayaran',
                                                  ),
                                                ),
                                              ],
                                            );
                                          },
                                        );
                                      },
                                    );

                                    if (!mounted) return;

                                    if (method != null) {
                                      try {
                                        await PaymentService().createPayment(
                                          token: token!,
                                          orderId: orderId,
                                          method: method,
                                        );
                                        if (!mounted) return;
                                        ScaffoldMessenger.of(
                                          this.context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Pesanan #$orderId dan pembayaran berhasil dibuat.',
                                            ),
                                          ),
                                        );
                                      } catch (e) {
                                        if (!mounted) return;
                                        ScaffoldMessenger.of(
                                          this.context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Pesanan #$orderId dibuat, tetapi pembayaran gagal: ${e.toString().replaceFirst('Exception: ', '')}',
                                            ),
                                          ),
                                        );
                                      }
                                    } else {
                                      ScaffoldMessenger.of(
                                        this.context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Pesanan #$orderId dibuat. Pembayaran belum dipilih.',
                                          ),
                                        ),
                                      );
                                    }

                                    setState(() => cart.clear());
                                    await loadOrders();
                                    reloadProducts();
                                  } catch (e) {
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(
                                      this.context,
                                    ).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Checkout gagal: ${e.toString().replaceFirst('Exception: ', '')}',
                                        ),
                                      ),
                                    );
                                  }
                                },
                          child: const Text('Lanjutkan'),
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  Future<void> showProductDetail(dynamic product) async {
    final id = int.tryParse(product['id'].toString()) ?? 0;
    final name = (product['name'] ?? 'Produk bunga').toString();
    final description =
        (product['description'] ?? 'Bunga cantik untuk orang tersayang.')
            .toString();
    final price = num.tryParse(product['price'].toString()) ?? 0;
    final stock = int.tryParse(product['stock'].toString()) ?? 0;
    final imageUrl = (product['imageUrl'] ?? '').toString();

    int quantity = 1;
    bool busy = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            Future<void> placeOrder() async {
              if (token == null) {
                Navigator.of(dialogContext).pop();
                await showAuthDialog();
                return;
              }

              if (stock <= 0 || quantity > stock || busy) return;

              setDialogState(() => busy = true);

              late Map<String, dynamic> result;

              try {
                result = await orderService.createOrder(
                  token: token!,
                  productId: id,
                  quantity: quantity,
                );
              } catch (e) {
                if (!mounted) return;

                setDialogState(() => busy = false);

                ScaffoldMessenger.of(this.context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Pesanan gagal: ${e.toString().replaceFirst('Exception: ', '')}',
                    ),
                  ),
                );
                return;
              }

              if (!mounted) return;

              final orderId = int.tryParse(
                (result['orderId'] ?? result['id'] ?? '').toString(),
              );

              Navigator.of(dialogContext).pop();

              if (!mounted) return;

              if (orderId == null) {
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(
                    content: Text('Pesanan dibuat, tetapi ID tidak ditemukan.'),
                  ),
                );
                await loadOrders();
                return;
              }

              String selectedMethod = 'transfer_bank';

              final method = await showDialog<String>(
                context: this.context,
                barrierDismissible: false,
                builder: (paymentContext) {
                  return StatefulBuilder(
                    builder: (paymentContext, setPaymentState) {
                      return AlertDialog(
                        backgroundColor: Colors.white,
                        title: const Text('Pilih Pembayaran'),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            RadioListTile<String>(
                              value: 'transfer_bank',
                              groupValue: selectedMethod,
                              title: const Text('Transfer Bank'),
                              onChanged: (value) {
                                if (value != null) {
                                  setPaymentState(() => selectedMethod = value);
                                }
                              },
                            ),
                            RadioListTile<String>(
                              value: 'e_wallet',
                              groupValue: selectedMethod,
                              title: const Text('E-Wallet'),
                              onChanged: (value) {
                                if (value != null) {
                                  setPaymentState(() => selectedMethod = value);
                                }
                              },
                            ),
                            RadioListTile<String>(
                              value: 'cod',
                              groupValue: selectedMethod,
                              title: const Text('Bayar di Tempat (COD)'),
                              onChanged: (value) {
                                if (value != null) {
                                  setPaymentState(() => selectedMethod = value);
                                }
                              },
                            ),
                          ],
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(paymentContext, null),
                            child: const Text('Nanti'),
                          ),
                          FilledButton(
                            onPressed: () =>
                                Navigator.pop(paymentContext, selectedMethod),
                            child: const Text('Buat Pembayaran'),
                          ),
                        ],
                      );
                    },
                  );
                },
              );

              if (!mounted) return;

              if (method == null) {
                ScaffoldMessenger.of(this.context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Pesanan #$orderId dibuat. Pembayaran belum dipilih.',
                    ),
                  ),
                );
              } else {
                try {
                  final payment = await PaymentService().createPayment(
                    token: token!,
                    orderId: orderId,
                    method: method,
                  );

                  if (!mounted) return;

                  ScaffoldMessenger.of(this.context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Pesanan #$orderId berhasil. '
                        'Metode: ${payment['method'] ?? method}. '
                        'Status: ${payment['status'] ?? 'pending'}.',
                      ),
                    ),
                  );
                } catch (e) {
                  if (!mounted) return;

                  ScaffoldMessenger.of(this.context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Pesanan #$orderId dibuat, tetapi pembayaran gagal: '
                        '${e.toString().replaceFirst('Exception: ', '')}',
                      ),
                    ),
                  );
                }
              }

              await loadOrders();
              reloadProducts();
            }

            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              contentPadding: const EdgeInsets.all(20),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: SizedBox(
                          height: 250,
                          width: double.infinity,
                          child: imageUrl.isNotEmpty
                              ? Image.network(
                                  imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => const ColoredBox(
                                    color: palePink,
                                    child: Icon(
                                      Icons.local_florist,
                                      size: 60,
                                      color: darkPink,
                                    ),
                                  ),
                                )
                              : const ColoredBox(
                                  color: palePink,
                                  child: Icon(
                                    Icons.local_florist,
                                    size: 60,
                                    color: darkPink,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        rupiah(price),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: darkPink,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
  decoration: BoxDecoration(
    color: palePink,
    borderRadius: BorderRadius.circular(20),
  ),
  child: Text(
    (product['categoryName'] ?? 'Bunga').toString(),
    style: const TextStyle(
      color: darkPink,
      fontWeight: FontWeight.w600,
    ),
  ),
),
const SizedBox(height: 12),
Text(description),
                      const SizedBox(height: 10),
                      Text(
                        stock > 0 ? 'Stok tersedia: $stock' : 'Stok habis',
                        style: const TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Text('Jumlah'),
                          const Spacer(),
                          IconButton(
                            onPressed: quantity > 1 && !busy
                                ? () => setDialogState(() => quantity--)
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text(
                            '$quantity',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                          IconButton(
                            onPressed: quantity < stock && !busy
                                ? () => setDialogState(() => quantity++)
                                : null,
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                      const Divider(),
                      Row(
                        children: [
                          const Text('Total'),
                          const Spacer(),
                          Text(
                            rupiah(price * quantity),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: darkPink,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: busy || stock <= 0
                              ? null
                              : () {
                                  addToCart(id, quantity, stock);
                                  Navigator.of(dialogContext).pop();
                                },
                          icon: const Icon(Icons.shopping_bag_outlined),
                          label: const Text('Pesan Sekarang'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: busy
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Tutup', style: TextStyle(color: darkPink)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Halaman awal: wajib login sebelum membuka fitur utama.
    if (token == null) {
      return BloomyAuthPage(
        authService: authService,
        onLoginSuccess: (newToken, userData) async {
          if (!mounted) return;
          setState(() {
            token = newToken;
            currentUser = userData;
          });
          await loadOrders();
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Login berhasil. Selamat datang di Bloomy!'),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Text(
              'Bloomy',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.local_florist_rounded, color: darkPink, size: 25),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Keranjang',
            onPressed: showCart,
            icon: const Icon(Icons.shopping_cart_outlined, color: darkPink),
          ),
          if (currentUser != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Center(
                child: Text(
                  currentUser!['username']?.toString() ?? 'Pembeli',
                  style: const TextStyle(
                    color: darkPink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: IndexedStack(
        index: selectedTab,
        children: [
          buildHome(),
          buildFavorites(),
          buildOrders(),
          buildProfile(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFFFE1E9),
        selectedIndex: selectedTab,
        onDestinationSelected: (index) {
          setState(() => selectedTab = index);
          if (index == 2) loadOrders();
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Favorit',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'Pesanan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget buildHome() {
    return FutureBuilder<List<dynamic>>(
      future: productsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: darkPink),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_off_rounded,
                    size: 56,
                    color: darkPink,
                  ),
                  const SizedBox(height: 12),
                  const Text('Produk belum berhasil dimuat.'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: reloadProducts,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        final products = snapshot.data ?? [];
        final filtered = products.where((product) {
          final name = (product['name'] ?? '').toString().toLowerCase();
          final matchesSearch = name.contains(searchQuery.toLowerCase());
          final matchesCategory = selectedCategory == 'Semua' ||
              name.contains(selectedCategory.toLowerCase());
          return matchesSearch && matchesCategory;
        }).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFFE0E9), Color(0xFFFFF5F7)],
                ),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: const Color(0xFFF8DCE5)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.75),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'BLOOM YOUR DAY',
                            style: TextStyle(
                              color: darkPink,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Bunga indah,\nuntuk setiap cerita.',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 25,
                            height: 1.25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Temukan buket spesial untuk orang tersayang.',
                          style: TextStyle(
                            color: Color(0xFF775B65),
                            fontSize: 12,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  ClipRRect(
  borderRadius: BorderRadius.circular(18),
  child: SizedBox(
    width: 100,
    height: 100,
    child: products.isNotEmpty &&
            (products.first['imageUrl'] ?? '').toString().isNotEmpty
        ? Image.network(
            products.first['imageUrl'].toString(),
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const ColoredBox(
              color: Color(0xFFFFE8EE),
              child: Icon(Icons.local_florist_rounded, size: 36, color: darkPink),
            ),
          )
        : const ColoredBox(
            color: Color(0xFFFFE8EE),
            child: Icon(Icons.local_florist_rounded, size: 36, color: darkPink),
          ),
  ),
),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'Temukan bunga',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Pilih bunga untuk momen spesialmu.',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: searchController,
              onChanged: (value) => setState(() => searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Cari nama bunga atau buket...',
                hintStyle: const TextStyle(fontSize: 13, color: Colors.black45),
                prefixIcon: const Icon(Icons.search_rounded, color: darkPink),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: Color(0xFFF3DCE4)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: pink, width: 1.5),
                ),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        tooltip: 'Hapus pencarian',
                        onPressed: () {
                          searchController.clear();
                          setState(() => searchQuery = '');
                        },
                        icon: const Icon(Icons.close_rounded, color: darkPink),
                      )
                    : null,
              ),
            ),
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: 5,
                separatorBuilder: (context, index) =>
                    const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  const categories = [
                    'Semua', 'Mawar', 'Lily', 'Matahari', 'Pastel'
                  ];
                  final category = categories[index];
                  final selected = selectedCategory == category;
                  return ChoiceChip(
                    label: Text(category),
                    selected: selected,
                    showCheckmark: false,
                    selectedColor: darkPink,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : darkPink,
                      fontWeight: FontWeight.w600,
                    ),
                    side: BorderSide(
                      color: selected ? darkPink : const Color(0xFFF3DCE4),
                    ),
                    onSelected: (_) {
                      setState(() => selectedCategory = category);
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            const SizedBox(height: 28),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Expanded(
                  child: Text(
                    'Produk Terlaris',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE8EF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${filtered.length} produk',
                    style: const TextStyle(
                      color: darkPink,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (filtered.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 36,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFF3DCE4)),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.local_florist_outlined,
                      size: 42,
                      color: darkPink,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Produk tidak ditemukan.',
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Coba gunakan kata pencarian lain.',
                      style: TextStyle(color: Colors.black54, fontSize: 12),
                    ),
                  ],
                ),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 1100
                      ? 4
                      : constraints.maxWidth >= 750
                      ? 3
                      : 2;

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: showAllProducts ? filtered.length : (filtered.length > 3 ? 3 : filtered.length),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      mainAxisExtent: 350,
                    ),
                    itemBuilder: (context, index) =>
                        productCard(filtered[index]),
                  );
                },
              ),
            if (filtered.length > 3) ...[
              const SizedBox(height: 18),
              Center(
                child: OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      showAllProducts = !showAllProducts;
                    });
                  },
                  icon: Icon(
                    showAllProducts
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.arrow_forward_rounded,
                  ),
                  label: Text(
                    showAllProducts
                        ? 'Tampilkan lebih sedikit'
                        : 'Lihat semua produk',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: darkPink,
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFFF0C8D5)),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 13,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget productCard(dynamic product) {
    final id = int.tryParse(product['id'].toString()) ?? 0;
    final name = (product['name'] ?? 'Produk bunga').toString();
    final price = num.tryParse(product['price'].toString()) ?? 0;
    final stock = int.tryParse(product['stock'].toString()) ?? 0;
    final imageUrl = (product['imageUrl'] ?? '').toString();

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showProductDetail(product),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFF8E1E8)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (imageUrl.isNotEmpty)
                      Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const ColoredBox(
                          color: Color(0xFFFFE8EE),
                          child: Center(
                            child: Icon(
                              Icons.local_florist_rounded,
                              size: 58,
                              color: darkPink,
                            ),
                          ),
                        ),
                      )
                    else
                      const ColoredBox(
                        color: Color(0xFFFFE8EE),
                        child: Center(
                          child: Icon(
                            Icons.local_florist_rounded,
                            size: 58,
                            color: darkPink,
                          ),
                        ),
                      ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: CircleAvatar(
                        backgroundColor: Colors.white,
                        child: IconButton(
                          tooltip: 'Favorit',
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            setState(() {
                              if (!favorites.add(id)) {
                                favorites.remove(id);
                              }
                            });
                          },
                          icon: Icon(
                            favorites.contains(id)
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: darkPink,
                            size: 21,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      rupiah(price),
                      style: const TextStyle(
                        color: darkPink,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      stock > 0 ? 'Stok tersedia: $stock' : 'Stok habis',
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Row(
                      children: [
                        Text(
                          'Lihat detail',
                          style: TextStyle(
                            color: darkPink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 15,
                          color: darkPink,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildFavorites() {
    return FutureBuilder<List<dynamic>>(
      future: productsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: darkPink),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: TextButton(
              onPressed: reloadProducts,
              child: const Text('Muat ulang produk'),
            ),
          );
        }

        final items = (snapshot.data ?? []).where((product) {
          final id = int.tryParse(product['id'].toString()) ?? 0;
          return favorites.contains(id);
        }).toList();

        if (items.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.favorite_border, size: 58, color: pink),
                SizedBox(height: 12),
                Text('Belum ada bunga favorit.'),
                Text('Tekan ikon hati pada produk yang kamu suka.'),
              ],
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: items
              .map(
                (product) => SizedBox(height: 320, child: productCard(product)),
              )
              .toList(),
        );
      },
    );
  }

  Future<void> showOrderDetail(dynamic order) async {
    if (token == null) return;

    final rawId = order['id'] ?? order['orderId'];
    final orderId = int.tryParse(rawId.toString());

    if (orderId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('ID pesanan tidak valid.')));
      return;
    }

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          const Center(child: CircularProgressIndicator(color: darkPink)),
    );

    try {
      final detail = await orderService.getOrderDetail(
        token: token!,
        orderId: orderId,
      );

      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();

      final items = (detail['items'] as List<dynamic>?) ?? [];
      final total = detail['totalPrice'] ?? detail['total_price'] ?? 0;
      final status = (detail['status'] ?? 'pending').toString();

      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Detail Pesanan #$orderId'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.receipt_long, color: darkPink),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Status: $status',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  if (items.isEmpty)
                    const Text('Detail item tidak tersedia.')
                  else
                    ...items.map((item) {
                      final name = item['productName'] ?? 'Produk bunga';
                      final quantity = item['quantity'] ?? 0;
                      final price = item['price'] ?? 0;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.local_florist_rounded,
                              color: pink,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name.toString(),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text('Jumlah: $quantity'),
                                  Text('Harga: ${rupiah(price)}'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        rupiah(total),
                        style: const TextStyle(
                          color: darkPink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Tutup'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;

      Navigator.of(context, rootNavigator: true).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memuat detail: ${e.toString().replaceFirst('Exception: ', '')}',
          ),
        ),
      );
    }
  }

  Widget buildOrders() {
    if (loadingOrders) {
      return const Center(child: CircularProgressIndicator(color: darkPink));
    }

    if (orders.isEmpty) {
      return RefreshIndicator(
        onRefresh: loadOrders,
        child: ListView(
          children: const [
            SizedBox(height: 150),
            Icon(Icons.receipt_long_rounded, size: 58, color: pink),
            SizedBox(height: 12),
            Center(
              child: Text(
                'Belum ada pesanan.',
                style: TextStyle(color: textColor),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: loadOrders,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Pesanan Saya',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 12),
          ...orders.map((order) {
            final orderId = order['id'] ?? order['orderId'] ?? '-';
            final total =
                order['totalPrice'] ??
                order['total_price'] ??
                order['total'] ??
                0;
            final status = (order['status'] ?? 'pending').toString();

            return Card(
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: palePink,
                  child: Icon(Icons.local_florist_rounded, color: darkPink),
                ),
                title: Text('Pesanan #$orderId'),
                subtitle: Text('${rupiah(total)}\nStatus: $status'),
                isThreeLine: true,
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => showOrderDetail(order),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget buildProfile() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 42,
              backgroundColor: Color(0xFFFFE1E9),
              child: Icon(Icons.person_rounded, size: 48, color: darkPink),
            ),
            const SizedBox(height: 16),
            Text(
              'Halo, ${currentUser?['username'] ?? 'Pembeli'}!',
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              currentUser?['email']?.toString() ?? '',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  token = null;
                  currentUser = null;
                  orders = [];
                  selectedTab = 0;
                  loadingOrders = false;
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Kamu telah logout.')),
                );
              },
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Logout'),
              style: OutlinedButton.styleFrom(foregroundColor: darkPink),
            ),
          ],
        ),
      ),
    );
  }
}

// Halaman autentikasi Bloomy dengan tampilan pink pastel.
class BloomyAuthPage extends StatefulWidget {
  final AuthService authService;
  final Future<void> Function(String token, Map<String, dynamic> user)
  onLoginSuccess;

  const BloomyAuthPage({
    super.key,
    required this.authService,
    required this.onLoginSuccess,
  });

  @override
  State<BloomyAuthPage> createState() => _BloomyAuthPageState();
}

class _BloomyAuthPageState extends State<BloomyAuthPage> {
  final formKey = GlobalKey<FormState>();
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isRegister = false;
  bool busy = false;
  bool obscurePassword = true;
  String? message;
  bool messageIsError = false;

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate() || busy) return;

    setState(() {
      busy = true;
      message = null;
    });

    try {
      if (isRegister) {
        await widget.authService.register(
          username: usernameController.text.trim(),
          email: emailController.text.trim(),
          password: passwordController.text,
        );

        if (!mounted) return;
        setState(() {
          isRegister = false;
          busy = false;
          passwordController.clear();
          message = 'Registrasi berhasil. Silakan login.';
          messageIsError = false;
        });
        return;
      }

      final result = await widget.authService.login(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      final user = Map<String, dynamic>.from(result['user'] as Map);
      final newToken = result['token']?.toString();

      if (newToken == null || newToken.isEmpty) {
        throw Exception('Token login tidak ditemukan.');
      }
      if (user['role']?.toString() != 'user') {
        throw Exception('Gunakan akun pembeli dengan role user.');
      }

      await widget.onLoginSuccess(newToken, user);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        busy = false;
        message = e.toString().replaceFirst('Exception: ', '');
        messageIsError = true;
      });
    }
  }

  InputDecoration fieldDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: const Color(0xFFB85C7A)),
      filled: true,
      fillColor: const Color(0xFFFFF5F7),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0xFFF5D9E1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0xFFB85C7A), width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const darkPink = Color(0xFFB85C7A);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F7),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                children: [
                  Container(
                    width: 94,
                    height: 94,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE1E9),
                      borderRadius: BorderRadius.circular(32),
                    ),
                    child: const Icon(
                      Icons.local_florist_rounded,
                      size: 57,
                      color: darkPink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'BLOOMY',
                    style: TextStyle(
                      color: darkPink,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Bunga indah, untuk setiap cerita.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF80636D), fontSize: 14),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(
                            0xFFB85C7A,
                          ).withValues(alpha: 0.09),
                          blurRadius: 28,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Form(
                      key: formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            isRegister
                                ? 'Buat akun Bloomy'
                                : 'Selamat datang kembali!',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF382A30),
                              fontSize: 23,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            isRegister
                                ? 'Daftar untuk menemukan bunga favoritmu.'
                                : 'Masuk dan temukan bunga spesial untuk orang tersayang.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF80636D),
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 24),
                          if (isRegister) ...[
                            TextFormField(
                              controller: usernameController,
                              textInputAction: TextInputAction.next,
                              decoration: fieldDecoration(
                                'Nama pengguna',
                                Icons.person_outline_rounded,
                              ),
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                  ? 'Nama pengguna wajib diisi.'
                                  : null,
                            ),
                            const SizedBox(height: 14),
                          ],
                          TextFormField(
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: fieldDecoration(
                              'Alamat email',
                              Icons.mail_outline_rounded,
                            ),
                            validator: (value) {
                              final email = value?.trim() ?? '';
                              if (email.isEmpty || !email.contains('@')) {
                                return 'Masukkan alamat email yang valid.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: passwordController,
                            obscureText: obscurePassword,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => submit(),
                            decoration:
                                fieldDecoration(
                                  'Kata sandi',
                                  Icons.lock_outline_rounded,
                                ).copyWith(
                                  suffixIcon: IconButton(
                                    onPressed: () => setState(
                                      () => obscurePassword = !obscurePassword,
                                    ),
                                    icon: Icon(
                                      obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: darkPink,
                                    ),
                                  ),
                                ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Kata sandi wajib diisi.';
                              }
                              if (isRegister && value.length < 6) {
                                return 'Kata sandi minimal 6 karakter.';
                              }
                              return null;
                            },
                          ),
                          if (message != null) ...[
                            const SizedBox(height: 14),
                            Text(
                              message!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: messageIsError
                                    ? const Color(0xFFB3261E)
                                    : const Color(0xFF39805A),
                                fontSize: 13,
                              ),
                            ),
                          ],
                          const SizedBox(height: 22),
                          SizedBox(
                            height: 54,
                            child: FilledButton(
                              onPressed: busy ? null : submit,
                              style: FilledButton.styleFrom(
                                backgroundColor: darkPink,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(17),
                                ),
                              ),
                              child: busy
                                  ? const SizedBox(
                                      width: 23,
                                      height: 23,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      isRegister ? 'Daftar Sekarang' : 'Masuk',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                isRegister
                                    ? 'Sudah punya akun? '
                                    : 'Belum punya akun? ',
                                style: const TextStyle(
                                  color: Color(0xFF80636D),
                                ),
                              ),
                              TextButton(
                                onPressed: busy
                                    ? null
                                    : () => setState(() {
                                        isRegister = !isRegister;
                                        message = null;
                                        passwordController.clear();
                                      }),
                                child: Text(
                                  isRegister ? 'Masuk' : 'Daftar',
                                  style: const TextStyle(
                                    color: darkPink,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Temukan buket yang membuat hari lebih bermakna.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF9A7B85), fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
