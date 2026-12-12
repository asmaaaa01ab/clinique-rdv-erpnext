import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:clinique_rdv/models/doctor.dart';
import 'package:clinique_rdv/screens/slots_screen.dart';
import 'package:clinique_rdv/services/api_service.dart';
import 'package:clinique_rdv/theme.dart';

void main() {
  test('la couleur d\'accent correspond aux maquettes', () {
    expect(AppColors.accent, const Color(0xFFD6FF4F));
  });

  test('les créneaux vont de 08:00 à 17:30 par pas de 30 minutes', () {
    expect(slotLabel(0), '08:00');
    expect(slotLabel(5), '10:30');
    expect(slotLabel(19), '17:30');
  });

  test('le service renvoie des médecins et des rendez-vous d\'exemple', () async {
    const api = ApiService();
    final doctors = await api.doctors();
    expect(doctors, isNotEmpty);
    expect(doctors.first, isA<Doctor>());
    expect(await api.myAppointments(), isNotEmpty);
  });
}
