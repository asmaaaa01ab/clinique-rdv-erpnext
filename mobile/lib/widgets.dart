import 'package:material_ui/material_ui.dart';
import 'theme.dart';

class GoButton extends StatelessWidget {
  const GoButton(this.label, this.onTap, {super.key});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.ink,
            foregroundColor: AppColors.accent,
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: const StadiumBorder(),
            textStyle: titleStyle(14),
          ),
          onPressed: onTap,
          child: Text(label),
        ),
      );
}

class PillField extends StatelessWidget {
  const PillField(this.hint, {this.obscure = false, super.key});
  final String hint;
  final bool obscure;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder b(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(99),
          borderSide: BorderSide(color: c, width: 2),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        obscureText: obscure,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: AppColors.mute),
          filled: true,
          fillColor: AppColors.soft,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          border: b(AppColors.ink),
          enabledBorder: b(AppColors.ink),
          focusedBorder: b(AppColors.green),
        ),
      ),
    );
  }
}
