import 'package:material_ui/material_ui.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final parts = _name.text.trim().split(RegExp(r'\s+'));
    if (parts.first.isEmpty) {
      setState(() => _error = 'Indiquez votre nom complet.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ApiService.instance.register(
        firstName: parts.first,
        lastName: parts.length > 1 ? parts.sublist(1).join(' ') : '',
        email: _email.text.trim(),
        mobile: _phone.text.trim(),
        password: _password.text,
      );
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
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
        appBar: AppBar(backgroundColor: Colors.white, elevation: 0),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Faisons\nconnaissance', style: titleStyle(28)),
              const SizedBox(height: 24),
              PillField('Nom complet', controller: _name),
              PillField('Téléphone',
                  controller: _phone, keyboard: TextInputType.phone),
              PillField('E-mail',
                  controller: _email, keyboard: TextInputType.emailAddress),
              PillField('Mot de passe (8 caractères minimum)',
                  controller: _password, obscure: true),
              ErrorText(_error),
              const SizedBox(height: 6),
              GoButton('Créer mon compte', _register, loading: _loading),
            ]),
          ),
        ),
      );
}
