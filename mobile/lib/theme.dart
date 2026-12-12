import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const ink = Color(0xFF052E24);
  static const green = Color(0xFF0A7A5A);
  static const green2 = Color(0xFF19C28F);
  static const mint = Color(0xFFBFF0DC);
  static const soft = Color(0xFFECFAF4);
  static const accent = Color(0xFFD6FF4F);
  static const mute = Color(0xFF5B7D71);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.green),
    scaffoldBackgroundColor: Colors.white,
    fontFamily: GoogleFonts.outfit().fontFamily,
  );
  return base.copyWith(
    textTheme: base.textTheme
        .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
  );
}

/// Style des titres (police Unbounded, comme les maquettes).
TextStyle titleStyle(double size, {Color? color}) => GoogleFonts.unbounded(
      fontSize: size,
      fontWeight: FontWeight.w900,
      letterSpacing: -size * 0.04,
      height: 1.05,
      color: color,
    );
