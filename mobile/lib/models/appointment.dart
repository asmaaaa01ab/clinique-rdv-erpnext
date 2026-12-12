class Appointment {
  const Appointment({
    required this.id,
    required this.doctorName,
    required this.speciality,
    required this.date,
    required this.time,
    required this.cabinet,
  });

  final String id;
  final String doctorName;
  final String speciality;
  final String date;
  final String time;
  final String cabinet;
}
