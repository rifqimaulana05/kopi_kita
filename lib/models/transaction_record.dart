class TransactionRecord {
  final int? id;
  final String customerName;
  final int? memberId;
  final String? memberName;
  final String pickupTime;
  final String notes;
  final String status;
  final int total;
  final int pointsEarned;
  final String createdAt;
  final int itemCount; // jumlah seluruh porsi
  final String menuNames; // ringkasan nama menu

  const TransactionRecord({
    this.id,
    required this.customerName,
    this.memberId,
    this.memberName,
    this.pickupTime = '',
    this.notes = '',
    this.status = 'Menunggu',
    required this.total,
    this.pointsEarned = 0,
    required this.createdAt,
    this.itemCount = 0,
    this.menuNames = '',
  });

  factory TransactionRecord.fromMap(Map<String, Object?> m) =>
      TransactionRecord(
        id: m['id'] as int?,
        customerName: m['customer_name'] as String,
        memberId: m['member_id'] as int?,
        memberName: m['member_name'] as String?,
        pickupTime: (m['pickup_time'] as String?) ?? '',
        notes: (m['notes'] as String?) ?? '',
        status: (m['status'] as String?) ?? 'Menunggu',
        total: m['total'] as int,
        pointsEarned: (m['points_earned'] as int?) ?? 0,
        createdAt: m['created_at'] as String,
        itemCount: (m['item_count'] as int?) ?? 0,
        menuNames: (m['menu_names'] as String?) ?? '',
      );
}
