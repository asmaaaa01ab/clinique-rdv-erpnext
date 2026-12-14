import 'package:material_ui/material_ui.dart';
import '../models/appointment.dart';
import '../services/api_service.dart';
import '../theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Appointment>> _future = ApiService.instance.myAppointments();

  Future<void> _open(String route) async {
    await Navigator.pushNamed(context, route);
    if (!mounted) return;
    setState(() {
      _future = ApiService.instance.myAppointments();
    });
  }

  static String _today() {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: FutureBuilder<List<Appointment>>(
            future: _future,
            builder: (context, snap) {
              if (snap.hasError) {
                return Center(
                    child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('${snap.error}', textAlign: TextAlign.center),
                ));
              }
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final all = snap.data!;
              final upcoming = all
                  .where((a) =>
                      a.date.compareTo(_today()) >= 0 && a.status != 'Cancelled')
                  .toList();
              final next = upcoming.isEmpty ? null : upcoming.first;
              return Padding(
                padding: const EdgeInsets.all(20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Bonjour ${ApiService.instance.fullName}',
                      style: const TextStyle(color: AppColors.mute)),
                  const SizedBox(height: 10),
                  _Hero(next),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Row(children: [
                      Expanded(
                        child: _Tile(
                            '+\nPrendre rendez-vous',
                            AppColors.accent,
                            const BorderRadius.only(
                                topLeft: Radius.circular(28),
                                topRight: Radius.circular(28),
                                bottomRight: Radius.circular(28),
                                bottomLeft: Radius.circular(70)),
                            () => _open('/doctors')),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(children: [
                          Expanded(
                            child: _Tile(
                                '${upcoming.length} rendez-vous',
                                AppColors.mint,
                                const BorderRadius.only(
                                    topLeft: Radius.circular(28),
                                    topRight: Radius.circular(70),
                                    bottomRight: Radius.circular(28),
                                    bottomLeft: Radius.circular(28)),
                                () => _open('/appointments')),
                          ),
                          const SizedBox(height: 10),
                          Expanded(
                            child: _Tile(
                                'Déconnexion',
                                Colors.white,
                                const BorderRadius.only(
                                    topLeft: Radius.circular(70),
                                    topRight: Radius.circular(28),
                                    bottomRight: Radius.circular(28),
                                    bottomLeft: Radius.circular(28)),
                                () {
                                  ApiService.instance.logout();
                                  Navigator.pushNamedAndRemoveUntil(
                                      context, '/', (route) => false);
                                },
                                border: true),
                          ),
                        ]),
                      ),
                    ]),
                  ),
                ]),
              );
            },
          ),
        ),
      );
}

class _Hero extends StatelessWidget {
  const _Hero(this.next);
  final Appointment? next;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: AppColors.green,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
            bottomLeft: Radius.circular(30),
            bottomRight: Radius.circular(90),
          ),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Prochain rendez-vous',
              style: TextStyle(color: Colors.white70)),
          Text(next?.time ?? '--:--', style: titleStyle(58, color: Colors.white)),
          const SizedBox(height: 6),
          Text(
            next == null
                ? 'Aucun rendez-vous prévu'
                : 'Dr ${next!.doctorName} · ${next!.department}\n${next!.dateLabel} · ${next!.serviceUnit}',
            style: const TextStyle(color: Colors.white),
          ),
        ]),
      );
}

class _Tile extends StatelessWidget {
  const _Tile(this.label, this.color, this.radius, this.onTap,
      {this.border = false});
  final String label;
  final Color color;
  final BorderRadius radius;
  final VoidCallback onTap;
  final bool border;

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color,
            borderRadius: radius,
            border: border ? Border.all(color: AppColors.ink, width: 2) : null,
          ),
          child: Align(
            alignment: Alignment.bottomLeft,
            child: Text(label, style: titleStyle(14)),
          ),
        ),
      );
}
