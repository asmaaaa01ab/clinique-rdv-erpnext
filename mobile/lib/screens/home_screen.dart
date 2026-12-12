import 'package:material_ui/material_ui.dart';
import '../theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Bonjour Asmae',
                  style: TextStyle(color: AppColors.mute)),
              const SizedBox(height: 10),
              Stack(children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: AppColors.green,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30), topRight: Radius.circular(30),
                      bottomLeft: Radius.circular(30), bottomRight: Radius.circular(90),
                    ),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Prochain rendez-vous',
                        style: TextStyle(color: Colors.white70)),
                    Text('10:30', style: titleStyle(58, color: Colors.white)),
                    const SizedBox(height: 6),
                    const Text('Dr Benali · Cardiologie\nCabinet 4, 2e étage',
                        style: TextStyle(color: Colors.white)),
                  ]),
                ),
                Positioned(
                  right: 16, top: 16,
                  child: Transform.rotate(
                    angle: -0.07,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(99)),
                      child: Text('DEMAIN', style: titleStyle(11)),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              Expanded(
                child: Row(children: [
                  Expanded(
                    child: _Tile('+  \nPrendre rendez-vous', AppColors.accent,
                        const BorderRadius.only(
                          topLeft: Radius.circular(28), topRight: Radius.circular(28),
                          bottomRight: Radius.circular(28), bottomLeft: Radius.circular(70)),
                        () => Navigator.pushNamed(context, '/doctors')),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(children: [
                      Expanded(
                        child: _Tile('2 billets actifs', AppColors.mint,
                            const BorderRadius.only(
                              topLeft: Radius.circular(28), topRight: Radius.circular(70),
                              bottomRight: Radius.circular(28), bottomLeft: Radius.circular(28)),
                            () => Navigator.pushNamed(context, '/appointments')),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: _Tile('Factures', Colors.white,
                            const BorderRadius.only(
                              topLeft: Radius.circular(70), topRight: Radius.circular(28),
                              bottomRight: Radius.circular(28), bottomLeft: Radius.circular(28)),
                            () {},
                            border: true),
                      ),
                    ]),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      );
}

class _Tile extends StatelessWidget {
  const _Tile(this.label, this.color, this.radius, this.onTap, {this.border = false});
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
