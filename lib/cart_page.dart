import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import 'models/cart_manager.dart';
import 'payment_qr_page.dart';
import 'dart:math';

class CartPage extends StatefulWidget {
  final List<CartItem> cartItems;
  final String orderType; // ✅ tambahkan ini

  const CartPage({
    Key? key,
    required this.cartItems,
    required this.orderType, // ✅ wajib diisi
  }) : super(key: key);

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  TextEditingController nameController = TextEditingController();
  TextEditingController tableController = TextEditingController();
  int? queueNumber; // ✅ nomor antrian otomatis

  @override
  void initState() {
    super.initState();
    if (widget.orderType == "Takeaway") {
      // ✅ generate nomor antrian acak, misalnya A100 - A999
      final random = Random();
      queueNumber = 100 + random.nextInt(900);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartItems = CartManager.cartItems;

    int totalHarga = cartItems.fold(
      0,
      (sum, item) => sum + (item.menuItem.price * item.quantity),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Keranjang', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Daftar item di keranjang
            Expanded(
              child: ListView.builder(
                itemCount: cartItems.length,
                itemBuilder: (context, index) {
                  final item = cartItems[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: Image.asset(
                        item.menuItem.image,
                        width: 50,
                        height: 50,
                      ),
                      title: Text(item.menuItem.name),
                      subtitle: Text('Rp ${item.menuItem.price}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: () {
                              setState(() {
                                if (item.quantity > 1) {
                                  item.quantity--;
                                } else {
                                  cartItems.remove(item);
                                }
                              });
                            },
                          ),
                          Text(item.quantity.toString()),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed: () {
                              setState(() {
                                item.quantity++;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            // Input nama & meja berdasarkan tipe order
            if (widget.orderType == "Dine In") ...[
              TextField(
                controller: nameController,
                style: const TextStyle(color: Colors.black),
                decoration: const InputDecoration(
                  labelText: "Nama Pelanggan",
                  labelStyle: TextStyle(color: Colors.black),
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black),
                  ),
                ),
              ),

              const SizedBox(height: 10),
              TextField(
                controller: tableController,
                decoration: const InputDecoration(
                  labelText: "Nomor Meja",
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black),
                  ),
                ),
              ),
            ] else ...[
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "Nama Pemesan (Takeaway)",
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // ✅ Tampilkan nomor antrian
              if (queueNumber != null)
                AnimatedOpacity(
                  opacity: 1,
                  duration: const Duration(milliseconds: 500),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Text(
                      "Nomor Antrian Anda: A$queueNumber",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],

            const SizedBox(height: 16),

            // Total Harga
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Total:",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  "Rp $totalHarga",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Tombol bayar
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (cartItems.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Keranjang masih kosong")),
                    );
                    return;
                  }

                  String name = nameController.text.trim();
                  if (name.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Masukkan nama terlebih dahulu"),
                      ),
                    );
                    return;
                  }

                  // Hitung total harga
                  int totalHarga = cartItems.fold(
                    0,
                    (sum, item) => sum + (item.menuItem.price * item.quantity),
                  );

                  // ✅ Kosongkan keranjang
                  CartManager.clearCart();

                  // ✅ Pindah ke halaman QR Payment
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          PaymentQRPage(totalHarga: totalHarga),
                    ),
                  );

                  // ✅ Jika takeaway, generate ulang nomor antrian untuk pesanan berikutnya
                  if (widget.orderType == "Takeaway") {
                    setState(() {
                      final random = Random();
                      queueNumber = 100 + random.nextInt(900);
                    });
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text("Bayar Sekarang"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
