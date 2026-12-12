import '../models/appointment.dart';
import '../models/doctor.dart';

/// Accès aux données. Pour l'instant : données d'exemple.
/// Ticket #10 : remplacer par des appels à l'API ERPNext
/// (/api/method/...), voir backend/.
class ApiService {
  const ApiService();

  Future<List<Doctor>> doctors() async => const [
        Doctor(id: 'HLC-PRAC-2026-00001', name: 'Dr Amina Benali',
            speciality: 'General Medicine', nextSlot: 'Lun. 09:00'),
        Doctor(id: 'HLC-PRAC-2026-00002', name: 'Dr Youssef El Idrissi',
            speciality: 'General Medicine', nextSlot: 'Lun. 09:30'),
        Doctor(id: 'HLC-PRAC-2026-00003', name: 'Dr Salma Tazi',
            speciality: 'Pediatrics', nextSlot: 'Mar. 10:00'),
        Doctor(id: 'HLC-PRAC-2026-00004', name: 'Dr Karim Alaoui',
            speciality: 'Dental', nextSlot: 'Mar. 14:00'),
      ];

  Future<List<Appointment>> myAppointments() async => const [
        Appointment(id: 'HLC-APP-2026-00001', doctorName: 'Dr Amina Benali',
            speciality: 'General Medicine', date: '14-12-2026',
            time: '09:00', cabinet: 'Cabinet 1'),
        Appointment(id: 'HLC-APP-2026-00003', doctorName: 'Dr Salma Tazi',
            speciality: 'Pediatrics', date: '15-12-2026',
            time: '10:00', cabinet: 'Cabinet 3'),
      ];
}
