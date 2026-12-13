import 'package:material_ui/material_ui.dart';
import 'theme.dart';

const Color kErrorColor = Color(0xFFB3261E);

class GoButton extends StatelessWidget {
  const GoButton(this.label, this.onTap, {this.loading = false, super.key});
  final String label;
  final VoidCallback? onTap;
  final bool loading;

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
          onPressed: loading ? null : onTap,
          child: loading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: AppColors.accent),
                )
              : Text(label),
        ),
      );
}

class PillField extends StatelessWidget {
  const PillField(this.hint,
      {this.controller, this.obscure = false, this.keyboard, super.key});
  final String hint;
  final TextEditingController? controller;
  final bool obscure;
  final TextInputType? keyboard;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder b(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(99),
          borderSide: BorderSide(color: c, width: 2),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboard,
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

class ErrorText extends StatelessWidget {
  const ErrorText(this.message, {super.key});
  final String? message;

  @override
  Widget build(BuildContext context) => message == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(message!, style: const TextStyle(color: kErrorColor)),
        );
}
