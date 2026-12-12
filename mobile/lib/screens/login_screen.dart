import 'package:material_ui/material_ui.dart';
import '../theme.dart';
import '../widgets.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.green,
        body: Column(children: [
          SizedBox(
            height: 300,
            width: double.infinity,
            child: Stack(children: [
              Positioned(
                left: 24, top: 70, right: 24,
                child: Text.rich(TextSpan(
                  style: titleStyle(32, color: Colors.white),
                  children: [
                    const TextSpan(text: 'Prenez soin\nde votre '),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Transform.rotate(
                        angle: -0.05,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                              color: AppColors.accent,
                              borderRadius: BorderRadius.circular(10)),
                          child: Text('temps',
                              style: titleStyle(32, color: AppColors.ink)),
                        ),
                      ),
                    ),
                  ],
                )),
              ),
              Positioned(
                left: 0, right: 0, bottom: 50, height: 90,
                child: CustomPaint(painter: _EcgPainter()),
              ),
            ]),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
              ),
              child: SingleChildScrollView(
                child: Column(children: [
                  const PillField('asmae@exemple.ma'),
                  const PillField('Mot de passe', obscure: true),
                  const SizedBox(height: 16),
                  GoButton('Entrer',
                      () => Navigator.pushReplacementNamed(context, '/home')),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/register'),
                    child: const Text('Nouveau ici ? Créer un compte',
                        style: TextStyle(color: AppColors.green)),
                  ),
                ]),
              ),
            ),
          ),
        ]),
      );
}

class _EcgPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 320, sy = size.height / 90;
    const pts = [
      [0, 50], [80, 50], [98, 14], [124, 82], [146, 30], [160, 50], [320, 50]
    ];
    final path = Path()..moveTo(pts[0][0] * sx, pts[0][1] * sy);
    for (final p in pts.skip(1)) {
      path.lineTo(p[0] * sx, p[1] * sy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
