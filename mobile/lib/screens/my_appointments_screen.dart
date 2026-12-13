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
          future: ApiService.instance.myAppointments(),
          builder: (context, snap) {
            if (snap.hasError) {
              return Center(child: Text('${snap.error}'));
            }
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final list = snap.data!;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              children: [
                Text('Mes rendez-vous', style: titleStyle(26)),
                const SizedBox(height: 16),
                if (list.isEmpty)
                  const Text('Aucun rendez-vous pour le moment.',
                      style: TextStyle(color: AppColors.mute)),
                for (final a in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(28),
                      onTap: () =>
                          Navigator.pushNamed(context, '/ticket', arguments: a),
                      child: Ink(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.soft,
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: Row(children: [
                          Text(a.time,
                              style: titleStyle(26, color: AppColors.green)),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Dr ${a.doctorName}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600)),
                                Text(
                                    '${a.department} · ${a.dateLabel} · ${a.serviceUnit}',
                                    style:
                                        const TextStyle(color: AppColors.mute)),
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
