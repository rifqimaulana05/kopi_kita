class MenuItem {
  final int? id;
  final String name;
  final int price;
  final int categoryId;
  final String? categoryName; // hanya terisi dari query JOIN

  const MenuItem({
    this.id,
    required this.name,
    required this.price,
    required this.categoryId,
    this.categoryName,
  });

  factory MenuItem.fromMap(Map<String, Object?> m) => MenuItem(
        id: m['id'] as int?,
        name: m['name'] as String,
        price: m['price'] as int,
        categoryId: m['category_id'] as int,
        categoryName: m['category_name'] as String?,
      );

  Map<String, Object?> toMap() =>
      {'id': id, 'name': name, 'price': price, 'category_id': categoryId};
}
