import 'package:flutter/material.dart';

class AuthTextField extends StatelessWidget {
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final String? errorText;
  final bool isError;
  final ValueChanged<String>? onChanged;

  const AuthTextField({
    super.key,
    required this.hint,
    required this.icon,
    required this.controller,
    this.errorText,
    this.isError = false,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final hasError = isError || errorText != null;
    final errorColor = Colors.red.shade700;
    final borderColor =
        hasError ? errorColor : const Color(0xFFBDBDBD);

    OutlineInputBorder border() => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        );

    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        prefixIcon: Icon(
          icon,
          color: hasError ? errorColor : null,
        ),
        hintText: hint,
        errorText: errorText,
        errorMaxLines: 2,
        border: border(),
        enabledBorder: border(),
        focusedBorder: border(),
      ),
    );
  }
}
