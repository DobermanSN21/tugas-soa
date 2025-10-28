import 'package:flutter/material.dart';
import 'menu_detail_page.dart';
import 'models/menu_item.dart';
import 'models/cart_item.dart';
import 'models/cart_manager.dart';
import 'cart_page.dart';

class MenuPage extends StatefulWidget {
  final String orderType;

  const MenuPage({super.key, required this.orderType});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  final List<MenuItem> menuItems = [
    MenuItem(
      name: 'Bubur Polos',
      price: 10000,
      image: 'assets/images/bubur_polos.png',
      description: 'Sajian Bubur Tanpa Topping Tambahan Apapun',
    ),
    MenuItem(
      name: 'Bubur Ayam Spesial',
      price: 20000,
      image: 'assets/images/bubur_ayam.png',
      description:
          'Bubur Ayam dengan topping ayam suwir, bawang goreng, dan kecap.',
    ),
    MenuItem(
      name: 'Bubur Ketan Hitam',
      price: 20000,
      image: 'assets/images/bubur_ketan.png',
      description: 'Bubur ketan hitam manis disajikan dengan santan gurih.',
    ),
    MenuItem(
      name: 'Bubur Kacang Hijau',
      price: 15000,
      image: 'assets/images/bubur_kacang.png',
    ),
    MenuItem(
      name: 'Bubur Asin',
      price: 20000,
      image: 'assets/images/bubur_asin.png',
    ),
    MenuItem(
      name: 'Bubur Sumsum',
      price: 25000,
      image: 'assets/images/bubur_sumsum.png',
    ),
    MenuItem(
      name: 'Bubur Mutiara',
      price: 20000,
      image: 'assets/images/bubur_mutiara.png',
    ),
  ];

  final List<String> availableDetails = [
    'Bubur Polos',
    'Bubur Ayam Spesial',
    'Bubur Ketan Hitam',
  ];

  void _updateCart() {
    setState(() {});
  }

  int get cartCount {
    return CartManager.cartItems.fold(0, (sum, item) => sum + item.quantity);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Menu (${widget.orderType})',
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Stack(
            alignment: Alignment.topRight,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.shopping_cart_outlined,
                  color: Colors.black,
                ),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CartPage(
                        cartItems: CartManager.cartItems,
                        orderType: widget.orderType,
                      ),
                    ),
                  );
                  _updateCart();
                },
              ),
              if (cartCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$cartCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),

      body: ListView.builder(
        itemCount: menuItems.length,
        padding: const EdgeInsets.all(12),
        itemBuilder: (context, index) {
          final item = menuItems[index];
          final hasDetail = availableDetails.contains(item.name);
          final existingCartItem = CartManager.cartItems.firstWhere(
            (cartItem) => cartItem.menuItem.name == item.name,
            orElse: () => CartItem(menuItem: item, quantity: 0),
          );

          return Card(
            color: Colors.white,
            elevation: 0.3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: const BorderSide(color: Colors.black12),
            ),
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: ListTile(
              splashColor: Colors.transparent,
              hoverColor: Colors.transparent,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              leading: Image.asset(item.image, width: 50, height: 50),
              title: Text(
                item.name,
                style: const TextStyle(color: Colors.black),
              ),
              subtitle: Text(
                'Rp ${item.price}',
                style: const TextStyle(color: Colors.black54),
              ),
              trailing: SizedBox(
                width: 110,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.remove_circle_outline,
                        color: Colors.black,
                      ),
                      onPressed: () {
                        setState(() {
                          if (existingCartItem.quantity > 1) {
                            existingCartItem.quantity--;
                          } else if (existingCartItem.quantity == 1) {
                            CartManager.cartItems.removeWhere(
                              (cartItem) => cartItem.menuItem.name == item.name,
                            );
                          }
                        });
                      },
                    ),
                    Text(
                      '${existingCartItem.quantity}',
                      style: const TextStyle(fontSize: 16, color: Colors.black),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.add_circle_outline,
                        color: Colors.black,
                      ),
                      onPressed: () {
                        setState(() {
                          if (existingCartItem.quantity == 0) {
                            CartManager.cartItems.add(
                              CartItem(menuItem: item, quantity: 1),
                            );
                          } else {
                            existingCartItem.quantity++;
                          }
                        });
                      },
                    ),
                  ],
                ),
              ),
              onTap: () {
                if (hasDetail) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MenuDetailPage(
                        item: item,
                        orderType: widget.orderType,
                      ),
                    ),
                  ).then((_) => _updateCart());
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: Colors.black87,
                      content: Text(
                        '${item.name} belum memiliki halaman detail.',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  );
                }
              },
            ),
          );
        },
      ),
    );
  }
}
