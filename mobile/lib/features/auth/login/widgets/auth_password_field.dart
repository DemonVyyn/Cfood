import 'package:flutter/material.dart';

class AuthPasswordField extends StatefulWidget {
  final String hint;
  final TextEditingController controller;
  final String? errorText;
  final bool isError;
  final ValueChanged<String>? onChanged;

  const AuthPasswordField({
    super.key,
    required this.hint,
    required this.controller,
    this.errorText,
    this.isError = false,
    this.onChanged,
  });

  @override
  State<AuthPasswordField> createState() =>
      _AuthPasswordFieldState();
}

class _AuthPasswordFieldState
    extends State<AuthPasswordField> {
  bool obscure = true;

  @override
  Widget build(BuildContext context) {
    final hasError = widget.isError || widget.errorText != null;
    final errorColor = Colors.red.shade700;
    final borderColor =
        hasError ? errorColor : const Color(0xFFBDBDBD);

    OutlineInputBorder border() => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        );

    return TextField(
      controller: widget.controller,
      obscureText: obscure,
      onChanged: widget.onChanged,
      decoration: InputDecoration(
        prefixIcon: Icon(
          Icons.lock_outline,
          color: hasError ? errorColor : null,
        ),
        suffixIcon: IconButton(
          onPressed: () {
            setState(() {
              obscure = !obscure;
            });
          },
          icon: Icon(
            obscure
                ? Icons.visibility_off
                : Icons.visibility,
          ),
        ),
        hintText: widget.hint,
        errorText: widget.errorText,
        errorMaxLines: 2,
        border: border(),
        enabledBorder: border(),
        focusedBorder: border(),
      ),
    );
  }
}
