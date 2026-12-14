class Slot {
  const Slot({required this.time, required this.free, required this.serviceUnit});

  factory Slot.fromJson(Map<String, dynamic> j) => Slot(
        time: j['time'] as String,
        free: j['free'] == true || j['free'] == 1,
        serviceUnit: (j['service_unit'] ?? '') as String,
      );

  final String time;
  final bool free;
  final String serviceUnit;
}

class AppointmentType {
  const AppointmentType({required this.name, required this.duration});

  factory AppointmentType.fromJson(Map<String, dynamic> j) => AppointmentType(
        name: j['name'] as String,
        duration: (j['duration'] as num?)?.toInt() ?? 30,
      );

  final String name;
  final int duration;
}
