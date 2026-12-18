import 'package:material_ui/material_ui.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email = _email.text.trim();
    if (email.isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'Saisissez votre e-mail et votre mot de passe.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ApiService.instance.login(email, _password.text);
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/home');
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.green,
        body: Column(children: [
          SizedBox(
            height: 300,
            width: double.infinity,
            child: Stack(children: [
              Positioned(
                left: 24,
                top: 70,
                right: 24,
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
                left: 0,
                right: 0,
                bottom: 50,
                height: 90,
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
                  PillField('E-mail',
                      controller: _email, keyboard: TextInputType.emailAddress),
                  PillField('Mot de passe', controller: _password, obscure: true),
                  ErrorText(_error),
                  const SizedBox(height: 6),
                  GoButton('Entrer', _login, loading: _loading),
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
