// lib/models/menu_item.dart
class MenuItem {
  final String name;
  final int price;
  final String image;
  final String? description;

  MenuItem({
    required this.name,
    required this.price,
    required this.image,
    this.description,
  });
}
