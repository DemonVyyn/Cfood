import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../auth_theme.dart';

/// Field khusus nomor HP Indonesia.
///
/// - HANYA "+62" yang dikunci / tampil tetap di field (prefixText).
/// - Controller cuma menyimpan angka yang diketik, maksimal 11,
///   otomatis dipisah spasi: "812 3456 7890".
/// - Tampilan akhir: "+62 812 3456 7890".
/// - Nilai yang dikirim ke backend diatur di register_page.dart
///   menjadi "081234567890" (format lokal, aman untuk unique check).
class AuthPhoneField extends StatefulWidget {
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final String? errorText;
  final bool isError;
  final ValueChanged<String>? onChanged;

  const AuthPhoneField({
    super.key,
    required this.hint,
    required this.icon,
    required this.controller,
    this.errorText,
    this.isError = false,
    this.onChanged,
  });

  /// Angka saja, tanpa "+62" dan tanpa spasi.
  static String digitsOf(String raw) =>
      raw.replaceAll(RegExp(r'\D'), '');

  @override
  State<AuthPhoneField> createState() => _AuthPhoneFieldState();
}

/// Satu-satunya pintu masuk teks: buang non-angka, buang awalan
/// kalau paste, potong 11, lalu kelompokkan 3 / 4 / 4.
class _PhoneFormatter extends TextInputFormatter {
  const _PhoneFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final allDigits =
        newValue.text.replaceAll(RegExp(r'\D'), '');

    // Kalau pengguna paste nomor jadi, awalannya dibuang karena
    // +62 sudah dikunci di prefix:
    //   +62812...  -> buang '62'
    //   0812...    -> buang '0'
    final strippedPrefix = allDigits.startsWith('62')
        ? 2
        : allDigits.startsWith('0')
            ? 1
            : 0;
    var digits = allDigits.substring(strippedPrefix);

    // Kunci utama: tidak boleh lebih dari 11 angka Indonesia.
    if (digits.length > 11) digits = digits.substring(0, 11);

    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i == 3 || i == 7) buffer.write(' ');
      buffer.write(digits[i]);
    }
    final text = buffer.toString();

    var cursor = newValue.selection.baseOffset;
    if (cursor < 0) cursor = 0;
    if (cursor > newValue.text.length) {
      cursor = newValue.text.length;
    }

    var digitsBefore = newValue.text
        .substring(0, cursor)
        .replaceAll(RegExp(r'\D'), '')
        .length;
    if (digitsBefore >= strippedPrefix) {
      digitsBefore -= strippedPrefix;
    }
    if (digitsBefore < 0) digitsBefore = 0;
    if (digitsBefore > digits.length) digitsBefore = digits.length;

    var offset = 0;
    var seen = 0;
    for (var i = 0; i < text.length; i++) {
      if (seen == digitsBefore) {
        offset = i;
        break;
      }
      final code = text.codeUnitAt(i);
      if (code >= 48 && code <= 57) seen++;
      offset = i + 1;
    }
    if (digitsBefore == 0) offset = 0;

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
      composing: TextRange.empty,
    );
  }
}

class _AuthPhoneFieldState extends State<AuthPhoneField> {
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
            keyboardType: TextInputType.phone,
            textInputAction:
                AuthTheme.actionFor(widget.hint),
            autofillHints:
                AuthTheme.autofillFor(widget.hint),
            inputFormatters: const [_PhoneFormatter()],
            style: AuthTheme.text(
              size: 15,
              weight: FontWeight.w600,
            ),
            decoration: AuthTheme.inputDecoration(
              hint: widget.hint,
              focused: focused,
              hasError: hasError,
              prefixIconData: widget.icon,
            ).copyWith(
              // Yang dikunci CUMA "+62". Spasi di belakangnya
              // sekadar pemisah sebelum angka yang diketik.
              prefixText: '+62 ',
              prefixStyle: AuthTheme.text(
                size: 15,
                weight: FontWeight.w600,
                color: focused
                    ? AuthTheme.brand
                    : AuthTheme.onSurface,
              ),
              hintText: '812 3456 7890',
            ),
          ),

          // Slot error tinggi tetap => tidak menggeser layout.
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