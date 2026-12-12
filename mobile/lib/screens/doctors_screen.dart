import 'package:material_ui/material_ui.dart';
import '../theme.dart';

class _Doc {
  const _Doc(this.ini, this.name, this.spec, this.slot, this.bg, this.fg);
  final String ini, name, spec;
  final String? slot;
  final Color bg, fg;
}

const _docs = [
  _Doc('NB', 'Dr Nadia Benali', 'Cardiologie', 'Demain 10:30', AppColors.green, Colors.white),
  _Doc('YA', 'Dr Youssef Alaoui', 'Généraliste', 'Auj. 16:00', AppColors.accent, AppColors.ink),
  _Doc('LT', 'Dr Lina Tazi', 'Pédiatrie', 'Jeu. 09:00', AppColors.mint, AppColors.ink),
  _Doc('KM', 'Dr Karim Mansouri', 'Dermatologie · complet', null, AppColors.soft, AppColors.mute),
];

class DoctorsScreen extends StatelessWidget {
  const DoctorsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(backgroundColor: Colors.white, elevation: 0),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            Text('Nos médecins', style: titleStyle(26)),
            const SizedBox(height: 16),
            for (final d in _docs)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(30),
                  onTap: d.slot == null ? null : () => Navigator.pushNamed(context, '/slots'),
                  child: Ink(
                    height: 104,
                    decoration: BoxDecoration(
                        color: d.bg, borderRadius: BorderRadius.circular(30)),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: Stack(children: [
                        Positioned(
                          right: -4, top: -14,
                          child: Text(d.ini,
                              style: titleStyle(84, color: d.fg.withValues(alpha: 0.22))),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Align(
                            alignment: Alignment.bottomLeft,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(d.name, style: titleStyle(14, color: d.fg)),
                                Text(d.spec, style: TextStyle(color: d.fg)),
                              ],
                            ),
                          ),
                        ),
                        if (d.slot != null)
                          Positioned(
                            right: 14, bottom: 14,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(99)),
                              child: Text(d.slot!,
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                            ),
                          ),
                      ]),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
}
