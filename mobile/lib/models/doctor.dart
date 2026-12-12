class Doctor {
  const Doctor({
    required this.id,
    required this.name,
    required this.speciality,
    this.nextSlot,
  });

  final String id;
  final String name;
  final String speciality;
  final String? nextSlot;
}
