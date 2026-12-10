class TransactionRecord {
  final int? id;
  final String customerName;
  final int total;
  final String createdAt;
  final int itemCount; // jumlah seluruh porsi
  final String menuNames; // ringkasan nama menu

  const TransactionRecord({
    this.id,
    required this.customerName,
    required this.total,
    required this.createdAt,
    this.itemCount = 0,
    this.menuNames = '',
  });

  factory TransactionRecord.fromMap(Map<String, Object?> m) =>
      TransactionRecord(
        id: m['id'] as int?,
        customerName: m['customer_name'] as String,
        total: m['total'] as int,
        createdAt: m['created_at'] as String,
        itemCount: (m['item_count'] as int?) ?? 0,
        menuNames: (m['menu_names'] as String?) ?? '',
      );
}
