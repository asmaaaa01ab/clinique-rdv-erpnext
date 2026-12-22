import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:clinique_rdv/models/appointment.dart';
import 'package:clinique_rdv/models/doctor.dart';
import 'package:clinique_rdv/models/slot.dart';
import 'package:clinique_rdv/theme.dart';

void main() {
  test('la couleur d’accent correspond aux maquettes', () {
    expect(AppColors.accent, const Color(0xFFD6FF4F));
  });

  test('Doctor.fromJson lit la réponse de l’API', () {
    final d = Doctor.fromJson({
      'id': 'HLC-PRAC-2026-00001',
      'name': 'Amina Benali',
      'department': 'General Medicine',
      'fee': 200,
    });
    expect(d.name, 'Amina Benali');
    expect(d.fee, 200);
    expect(d.initials, 'AB');
  });

  test('Appointment.fromJson et dateLabel', () {
    final a = Appointment.fromJson({
      'id': 'HLC-APP-2026-00001',
      'doctor_name': 'Amina Benali',
      'department': 'General Medicine',
      'appointment_type': 'Check-up',
      'date': '2026-12-14',
      'time': '09:00',
      'service_unit': 'Cabinet 1 - CN',
      'status': 'Scheduled',
      'invoiced': 1,
    });
    expect(a.dateLabel, '14-12-2026');
    expect(a.invoiced, isTrue);
  });

  test('Slot.fromJson', () {
    final s = Slot.fromJson({'time': '09:15', 'free': true, 'service_unit': 'Cabinet 1 - CN'});
    expect(s.time, '09:15');
    expect(s.free, isTrue);
  });

  test('Appointment : annulation proposée seulement si le serveur l’autorise', () {
    Map<String, dynamic> json(String status, bool canCancel) => {
          'id': 'HLC-APP-2026-00002',
          'doctor_name': 'Salma Tazi',
          'appointment_type': 'Consultation',
          'date': '2026-12-21',
          'time': '10:30',
          'status': status,
          'invoiced': 0,
          'can_cancel': canCancel,
        };
    final open = Appointment.fromJson(json('Scheduled', true));
    final cancelled = Appointment.fromJson(json('Cancelled', false));
    expect(open.canCancel, isTrue);
    expect(open.cancelled, isFalse);
    expect(cancelled.canCancel, isFalse);
    expect(cancelled.cancelled, isTrue);
    final old = json('Scheduled', true)..remove('can_cancel');
    expect(Appointment.fromJson(old).canCancel, isFalse);
  });
}