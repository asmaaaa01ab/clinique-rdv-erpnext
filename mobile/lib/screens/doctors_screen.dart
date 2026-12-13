import 'package:material_ui/material_ui.dart';
import '../models/doctor.dart';
import '../services/api_service.dart';
import '../theme.dart';

const _palette = [
  [AppColors.green, Colors.white],
  [AppColors.accent, AppColors.ink],
  [AppColors.mint, AppColors.ink],
  [AppColors.soft, AppColors.ink],
];

class DoctorsScreen extends StatelessWidget {
  const DoctorsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(backgroundColor: Colors.white, elevation: 0),
        body: FutureBuilder<List<Doctor>>(
          future: ApiService.instance.doctors(),
          builder: (context, snap) {
            if (snap.hasError) {
              return Center(child: Text('${snap.error}'));
            }
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final docs = snap.data!;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              children: [
                Text('Nos médecins', style: titleStyle(26)),
                const SizedBox(height: 16),
                for (var i = 0; i < docs.length; i++)
                  _DoctorCard(docs[i], _palette[i % _palette.length]),
              ],
            );
          },
        ),
      );
}

class _DoctorCard extends StatelessWidget {
  const _DoctorCard(this.doctor, this.colors);
  final Doctor doctor;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final fg = colors[1];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: () => Navigator.pushNamed(context, '/slots', arguments: doctor),
        child: Ink(
          height: 104,
          decoration: BoxDecoration(
              color: colors[0], borderRadius: BorderRadius.circular(30)),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: Stack(children: [
              Positioned(
                right: -4,
                top: -14,
                child: Text(doctor.initials,
                    style: titleStyle(84, color: fg.withValues(alpha: 0.22))),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Dr ${doctor.name}', style: titleStyle(14, color: fg)),
                      Text(doctor.department, style: TextStyle(color: fg)),
                    ],
                  ),
                ),
              ),
              Positioned(
                right: 14,
                bottom: 14,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(99)),
                  child: Text('${doctor.fee.toStringAsFixed(0)} MAD',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 12)),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
