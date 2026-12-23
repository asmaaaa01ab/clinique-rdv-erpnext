import 'package:material_ui/material_ui.dart';
import '../models/appointment.dart';
import '../services/api_service.dart';
import '../theme.dart';

class MyAppointmentsScreen extends StatefulWidget {
  const MyAppointmentsScreen({super.key});

  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends State<MyAppointmentsScreen> {
  late Future<List<Appointment>> _future = ApiService.instance.myAppointments();
  String? _cancelling; // id du rendez-vous en cours d'annulation

  void _reload() =>
      setState(() => _future = ApiService.instance.myAppointments());

  Future<void> _cancel(Appointment a) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Annuler ce rendez-vous ?'),
        content: Text('Dr ${a.doctorName}\n${a.dateLabel} à ${a.time}'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Garder')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Annuler le RDV')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _cancelling = a.id);
    var message = 'Rendez-vous annulé.';
    try {
      await ApiService.instance.cancelAppointment(a.id);
    } on ApiException catch (e) {
      message = e.message;
    } catch (e) {
      // Toute autre erreur : on arrête le chargement et on l'affiche.
      message = 'Erreur inattendue : $e';
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    _cancelling = null;
    _reload();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(backgroundColor: Colors.white, elevation: 0),
        body: FutureBuilder<List<Appointment>>(
          future: _future,
          builder: (context, snap) {
            if (snap.hasError) {
              return Center(child: Text('${snap.error}'));
            }
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final list = snap.data!;
            return RefreshIndicator(
              onRefresh: () async {
                _reload();
                await _future;
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                children: [
                  Text('Mes rendez-vous', style: titleStyle(26)),
                  const SizedBox(height: 16),
                  if (list.isEmpty)
                    const Text('Aucun rendez-vous pour le moment.',
                        style: TextStyle(color: AppColors.mute)),
                  for (final a in list) _card(a),
                ],
              ),
            );
          },
        ),
      );

  Widget _card(Appointment a) {
    final cancelled = a.cancelled;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: cancelled
            ? null
            : () => Navigator.pushNamed(context, '/ticket', arguments: a),
        child: Ink(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cancelled ? Colors.black12 : AppColors.soft,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(children: [
            Row(children: [
              Text(a.time,
                  style: titleStyle(26,
                      color: cancelled ? AppColors.mute : AppColors.green)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Dr ${a.doctorName}',
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            decoration:
                                cancelled ? TextDecoration.lineThrough : null)),
                    Text('${a.department} · ${a.dateLabel} · ${a.serviceUnit}',
                        style: const TextStyle(color: AppColors.mute)),
                    if (cancelled)
                      const Text('Annulé',
                          style: TextStyle(
                              color: kCancelledColor,
                              fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ]),
            if (a.canCancel)
              Align(
                alignment: Alignment.centerRight,
                child: _cancelling == a.id
                    ? const Padding(
                        padding: EdgeInsets.all(8),
                        child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2)),
                      )
                    : TextButton(
                        onPressed: () => _cancel(a),
                        child: const Text('Annuler',
                            style: TextStyle(color: kCancelledColor)),
                      ),
              ),
          ]),
        ),
      ),
    );
  }
}

const Color kCancelledColor = Color(0xFFB3261E);