class TransactionItem {
  final int? id;
  final int menuId;
  final String customerName;
  final int quantity;
  final int total;
  final String createdAt;
  final String? menuName; // hanya terisi dari query JOIN

  const TransactionItem({
    this.id,
    required this.menuId,
    required this.customerName,
    required this.quantity,
    required this.total,
    required this.createdAt,
    this.menuName,
  });

  factory TransactionItem.fromMap(Map<String, Object?> m) => TransactionItem(
        id: m['id'] as int?,
        menuId: m['menu_id'] as int,
        customerName: m['customer_name'] as String,
        quantity: m['quantity'] as int,
        total: m['total'] as int,
        createdAt: m['created_at'] as String,
        menuName: m['menu_name'] as String?,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'menu_id': menuId,
        'customer_name': customerName,
        'quantity': quantity,
        'total': total,
        'created_at': createdAt,
      };
}
