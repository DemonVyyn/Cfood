import 'package:flutter/material.dart';

import '../../auth_theme.dart';

class AuthTextField extends StatefulWidget {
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
  State<AuthTextField> createState() =>
      _AuthTextFieldState();
}

class _AuthTextFieldState
    extends State<AuthTextField> {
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

    return Semantics(
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            focusNode: _focusNode,
            controller: widget.controller,
            onChanged: widget.onChanged,
            keyboardType:
                AuthTheme.keyboardFor(widget.hint),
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
              prefixIconData: widget.icon,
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