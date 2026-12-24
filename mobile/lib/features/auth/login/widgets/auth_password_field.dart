import 'package:flutter/material.dart';

import '../../auth_theme.dart';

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

  late final FocusNode _focusNode = FocusNode()
    ..addListener(() {
      if (mounted) setState(() {});
    });

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasError =
        widget.isError || widget.errorText != null;
    final focused = _focusNode.hasFocus;
    final label = AuthTheme.labelFor(widget.hint);

    final suffixIcon = Semantics(
      button: true,
      label: obscure
          ? 'Tampilkan kata sandi'
          : 'Sembunyikan kata sandi',
      child: IconButton(
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(
          minWidth: 40,
          minHeight: 40,
        ),
        onPressed: () {
          setState(() {
            obscure = !obscure;
          });
        },
        icon: Icon(
          obscure
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
          size: 20,
          color: AuthTheme.onSurfaceVariant,
        ),
      ),
    );

    return Semantics(
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            focusNode: _focusNode,
            controller: widget.controller,
            obscureText: obscure,
            onChanged: widget.onChanged,
            textInputAction:
                AuthTheme.actionFor(widget.hint),
            autofillHints:
                AuthTheme.autofillFor(widget.hint),
            style: AuthTheme.text(
              size: 15,
              weight: FontWeight.w600,
            ),
            decoration: AuthTheme.inputDecoration(
              hint: widget.hint,
              focused: focused,
              hasError: hasError,
              prefixIconData: Icons.lock_outline,
              suffixIcon: suffixIcon,
            ),
          ),

          // Tinggi tetap => error TIDAK menggeser layout.
          SizedBox(
            height: 20,
            child: widget.errorText != null
                ? Padding(
                    padding: const EdgeInsets.only(
                      top: 5,
                      left: 6,
                    ),
                    child: Text(
                      widget.errorText!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AuthTheme.text(
                        size: 11,
                        weight: FontWeight.w600,
                        color: AuthTheme.error,
                      ),
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}