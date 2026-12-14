class Member {
  final int? id;
  final String name;
  final String phone;
  final int points;

  const Member({this.id, required this.name, required this.phone, this.points = 0});

  factory Member.fromMap(Map<String, Object?> m) => Member(
        id: m['id'] as int?,
        name: m['name'] as String,
        phone: m['phone'] as String,
        points: (m['points'] as int?) ?? 0,
      );

  Map<String, Object?> toMap() =>
      {'id': id, 'name': name, 'phone': phone, 'points': points};
}
