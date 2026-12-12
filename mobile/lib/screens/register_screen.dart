import 'package:material_ui/material_ui.dart';
import '../theme.dart';
import '../widgets.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(backgroundColor: Colors.white, elevation: 0),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Faisons\nconnaissance', style: titleStyle(28)),
              const SizedBox(height: 14),
              Row(children: [
                for (var i = 0; i < 3; i++)
                  Expanded(
                    child: Container(
                      height: 6,
                      margin: const EdgeInsets.only(right: 5),
                      decoration: BoxDecoration(
                        color: i < 2 ? AppColors.green : AppColors.mint,
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                  ),
              ]),
              const SizedBox(height: 18),
              Container(
                width: 84, height: 84, alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(48), topRight: Radius.circular(36),
                    bottomRight: Radius.circular(46), bottomLeft: Radius.circular(38),
                  ),
                ),
                child: Text('AB', style: titleStyle(30)),
              ),
              const SizedBox(height: 18),
              const PillField('Nom complet'),
              const PillField('Téléphone'),
              const PillField('E-mail'),
              const PillField('Mot de passe (8 caractères minimum)', obscure: true),
              const SizedBox(height: 12),
              GoButton('Créer mon compte',
                  () => Navigator.pushReplacementNamed(context, '/home')),
            ]),
          ),
        ),
      );
}
