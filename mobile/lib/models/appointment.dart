class Appointment {
  const Appointment({
    required this.id,
    required this.doctorName,
    required this.department,
    required this.type,
    required this.date,
    required this.time,
    required this.serviceUnit,
    required this.status,
    required this.invoiced,
    this.canCancel = false,
  });

  factory Appointment.fromJson(Map<String, dynamic> j) => Appointment(
        id: j['id'] as String,
        doctorName: (j['doctor_name'] ?? '') as String,
        department: (j['department'] ?? '') as String,
        type: (j['appointment_type'] ?? '') as String,
        date: j['date'] as String,
        time: j['time'] as String,
        serviceUnit: (j['service_unit'] ?? '') as String,
        status: (j['status'] ?? '') as String,
        invoiced: j['invoiced'] == 1 || j['invoiced'] == true,
        canCancel: j['can_cancel'] == true || j['can_cancel'] == 1,
      );

  final String id;
  final String doctorName;
  final String department;
  final String type;
  final String date; // AAAA-MM-JJ
  final String time; // HH:MM
  final String serviceUnit;
  final String status;
  final bool invoiced;
  final bool canCancel; // calculé par le serveur : à venir, non facturé, pas déjà annulé

  bool get cancelled => status == 'Cancelled';

  /// JJ-MM-AAAA
  String get dateLabel {
    final p = date.split('-');
    return p.length == 3 ? '${p[2]}-${p[1]}-${p[0]}' : date;
  }
}