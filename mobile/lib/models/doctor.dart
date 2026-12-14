class Doctor {
  const Doctor({
    required this.id,
    required this.name,
    required this.department,
    required this.fee,
  });

  factory Doctor.fromJson(Map<String, dynamic> j) => Doctor(
        id: j['id'] as String,
        name: j['name'] as String,
        department: (j['department'] ?? '') as String,
        fee: (j['fee'] as num?)?.toDouble() ?? 0,
      );

  final String id;
  final String name;
  final String department;
  final double fee;

  String get initials => name
      .split(' ')
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w[0].toUpperCase())
      .join();
}
