class MenuItem {
  final int? id;
  final String name;
  final String description;
  final int price;
  final int categoryId;
  final bool isFavorite;
  final String? categoryName; // hanya terisi dari query JOIN

  const MenuItem({
    this.id,
    required this.name,
    this.description = '',
    required this.price,
    required this.categoryId,
    this.isFavorite = false,
    this.categoryName,
  });

  factory MenuItem.fromMap(Map<String, Object?> m) => MenuItem(
        id: m['id'] as int?,
        name: m['name'] as String,
        description: (m['description'] as String?) ?? '',
        price: m['price'] as int,
        categoryId: m['category_id'] as int,
        isFavorite: ((m['is_favorite'] as int?) ?? 0) == 1,
        categoryName: m['category_name'] as String?,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'price': price,
        'category_id': categoryId,
        'is_favorite': isFavorite ? 1 : 0,
      };

  MenuItem copyWith({bool? isFavorite}) => MenuItem(
        id: id,
        name: name,
        description: description,
        price: price,
        categoryId: categoryId,
        isFavorite: isFavorite ?? this.isFavorite,
        categoryName: categoryName,
      );
}
