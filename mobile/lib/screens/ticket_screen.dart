import 'package:material_ui/material_ui.dart';
import '../theme.dart';

class TicketScreen extends StatelessWidget {
  const TicketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final time = (ModalRoute.of(context)?.settings.arguments as String?) ?? '10:30';
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('C’est\nréservé.', style: titleStyle(26)),
            const SizedBox(height: 24),
            Transform.rotate(
              angle: -0.05,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.green,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: const [BoxShadow(color: AppColors.mint, offset: Offset(0, 12))],
                ),
                padding: const EdgeInsets.all(20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Dr Nadia Benali', style: TextStyle(color: Colors.white70)),
                  Text('Cardiologie', style: titleStyle(15, color: Colors.white)),
                  const SizedBox(height: 8),
                  Text(time, style: titleStyle(54, color: AppColors.accent)),
                  const Text('Jeudi 3 décembre 2026 · Cabinet 4',
                      style: TextStyle(color: Colors.white70)),
                  const Divider(color: Colors.white38, height: 32, thickness: 2),
                  SizedBox(
                    height: 46,
                    child: Row(children: [
                      for (final w in [2.0, 3.0, 5.0, 2.0, 1.0, 4.0, 2.0, 5.0, 1.0, 3.0, 2.0, 4.0, 1.0, 3.0, 5.0, 2.0, 1.0, 4.0])
                        Container(
                          width: w,
                          margin: const EdgeInsets.only(right: 3),
                          color: Colors.white,
                        ),
                    ]),
                  ),
                  const SizedBox(height: 8),
                  const Center(
                    child: Text('RDV-2026-0148',
                        style: TextStyle(color: Colors.white, letterSpacing: 2)),
                  ),
                ]),
              ),
            ),
            const Spacer(),
            Center(
              child: TextButton(
                onPressed: () => Navigator.popUntil(context, ModalRoute.withName('/home')),
                child: const Text('Retour à l’accueil',
                    style: TextStyle(color: AppColors.green, fontWeight: FontWeight.w600)),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
