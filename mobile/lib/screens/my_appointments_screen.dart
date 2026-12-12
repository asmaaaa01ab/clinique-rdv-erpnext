import 'package:material_ui/material_ui.dart';
import '../models/appointment.dart';
import '../services/api_service.dart';
import '../theme.dart';

class MyAppointmentsScreen extends StatelessWidget {
  const MyAppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(backgroundColor: Colors.white, elevation: 0),
        body: FutureBuilder<List<Appointment>>(
          future: const ApiService().myAppointments(),
          builder: (context, snap) {
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final list = snap.data!;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              children: [
                Text('Mes rendez-vous', style: titleStyle(26)),
                const SizedBox(height: 16),
                for (final a in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(28),
                      onTap: () => Navigator.pushNamed(context, '/ticket',
                          arguments: a.time),
                      child: Ink(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.soft,
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: Row(children: [
                          Text(a.time, style: titleStyle(26, color: AppColors.green)),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(a.doctorName,
                                    style: const TextStyle(fontWeight: FontWeight.w600)),
                                Text('${a.speciality} · ${a.date} · ${a.cabinet}',
                                    style: const TextStyle(color: AppColors.mute)),
                              ],
                            ),
                          ),
                        ]),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      );
}
