class TransactionLine {
  final int? id;
  final int transactionId;
  final int menuId;
  final int quantity;
  final int price;
  final String? menuName; // hanya terisi dari query JOIN

  const TransactionLine({
    this.id,
    required this.transactionId,
    required this.menuId,
    required this.quantity,
    required this.price,
    this.menuName,
  });

  int get subtotal => price * quantity;

  factory TransactionLine.fromMap(Map<String, Object?> m) => TransactionLine(
        id: m['id'] as int?,
        transactionId: m['transaction_id'] as int,
        menuId: m['menu_id'] as int,
        quantity: m['quantity'] as int,
        price: m['price'] as int,
        menuName: m['menu_name'] as String?,
      );
}
