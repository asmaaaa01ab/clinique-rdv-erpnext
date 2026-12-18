import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/doctors_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/my_appointments_screen.dart';
import 'screens/register_screen.dart';
import 'screens/slots_screen.dart';
import 'screens/ticket_screen.dart';
import 'services/api_service.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await ApiService.instance.restoreSession();
  runApp(const CliniqueApp());
}

class CliniqueApp extends StatelessWidget {
  const CliniqueApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Clinique RDV',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        initialRoute: ApiService.instance.loggedIn ? '/home' : '/',
        routes: {
          '/': (_) => const LoginScreen(),
          '/register': (_) => const RegisterScreen(),
          '/home': (_) => const HomeScreen(),
          '/doctors': (_) => const DoctorsScreen(),
          '/slots': (_) => const SlotsScreen(),
          '/appointments': (_) => const MyAppointmentsScreen(),
          '/ticket': (_) => const TicketScreen(),
        },
      );
}