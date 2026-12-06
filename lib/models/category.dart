class Category {
  final int? id;
  final String name;
  final String description;

  const Category({this.id, required this.name, this.description = ''});

  factory Category.fromMap(Map<String, Object?> m) => Category(
        id: m['id'] as int?,
        name: m['name'] as String,
        description: (m['description'] as String?) ?? '',
      );

  Map<String, Object?> toMap() =>
      {'id': id, 'name': name, 'description': description};
}
