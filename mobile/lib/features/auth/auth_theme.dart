import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';

/// Token desain khusus alur autentikasi.
/// Sengaja terpisah dari AppColors agar perubahan identitas
/// di halaman login/register tidak merembes ke home/checkout/profile.
abstract class AuthTheme {
  // Brand — hijau CTA yang dipakai tombol asli proyek (#0CB52A),
  // sama dengan warna pada referensi gambar (#01B52D).
  static const Color brand = Color(0xFF0CB52A);
  static const Color brandEnd = Color(0xFF0CB52A);
  static const Color onBrand = AppColors.onPrimary;  // #FFFFFF

  // Surfaces & teks — token Material-Eco yang dipakai modul lain
  static const Color surface =
      AppColors.surfaceContainerLowest;            // #FFFFFF
  static const Color surfaceContainerLow =
      AppColors.surfaceContainerLow;              // #F6F3F2
  static const Color onSurface = AppColors.onSurface;
  static const Color onSurfaceVariant =
      AppColors.onSurfaceVariant;
  static const Color error = AppColors.error;

  /// outlineVariant proyek diturunkan alphanya saat dipakai
  /// sebagai border field (tidak terlalu tebal di atas putih).
  static final Color outline =
      AppColors.outlineVariant.withValues(alpha: 0.45);

  /// Gambar referensi memakai warna SOLID, bukan gradasi.
  /// Nama tetap brandGradient agar 5 file komponen tidak perlu diubah.
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [brand, brand],
  );

  // Radius
  static const double radiusField = 16;
  static const double radiusCard = 28;
  static const double radiusPill = 999;

  // Motion
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 300);
  static const Curve curve = Curves.easeInOutCubic;

  /// Satu sumber tipografi untuk seluruh alur auth.
  static TextStyle text({
    required double size,
    FontWeight weight = FontWeight.w500,
    Color color = onSurface,
    double? height,
    double letterSpacing = 0,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  /// Label persisten diturunkan dari hint, sehingga
  /// login_page.dart dan register_page.dart tidak perlu diubah.
  static String labelFor(String hint) {
    switch (hint) {
      case 'nama@gmail.com':
      case 'nama@email.com':
        return 'Email Address';
      case 'Password':
        return 'Password';
      case 'Konfirmasi password':
        return 'Konfirmasi Password';
      case 'Nama lengkap':
        return 'Nama Lengkap';
      case 'Nomor telepon':
        return 'Nomor Telepon';
      case 'Nama toko':
        return 'Nama Toko';
      case 'Alamat toko':
        return 'Alamat Toko';
      case 'Nomor telepon toko':
        return 'Nomor Telepon Toko';
      case 'Deskripsi toko':
        return 'Deskripsi Toko';
      default:
        return hint.isEmpty
            ? ''
            : '${hint[0].toUpperCase()}${hint.substring(1)}';
    }
  }

  static bool isEmail(String hint) => hint.contains('@');
  static bool isPhone(String hint) =>
      hint.toLowerCase().contains('telepon');
  static bool isPassword(String hint) =>
      hint.toLowerCase().contains('password');

  static TextInputType keyboardFor(String hint) {
    if (isEmail(hint)) return TextInputType.emailAddress;
    if (isPhone(hint)) return TextInputType.phone;
    return TextInputType.text;
  }

  static List<String>? autofillFor(String hint) {
    if (isEmail(hint)) return const [AutofillHints.email];
    if (isPassword(hint)) return const [AutofillHints.password];
    if (isPhone(hint)) {
      return const [AutofillHints.telephoneNumber];
    }
    if (hint == 'Nama lengkap') {
      return const [AutofillHints.name];
    }
    return null;
  }

  static TextInputAction actionFor(String hint) =>
      hint == 'Konfirmasi password' || hint == 'Deskripsi toko'
          ? TextInputAction.done
          : TextInputAction.next;

  static OutlineInputBorder _outline(
    Color color,
    double width,
  ) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(radiusField),
      borderSide: BorderSide(color: color, width: width),
      gapPadding: 4,
    );
  }

  /// Satu konstruktor InputDecoration untuk SEMUA field auth.
  /// auth_text_field.dart dan auth_password_field.dart memakai
  /// fungsi yang sama => mustahil keduanya beda gaya lagi.
  ///
  /// labelText + OutlineInputBorder memberi animasi bawaan
  /// Material: label naik dari tengah ke takik (gap) di garis
  /// border saat field difokus / sudah berisi.
  static InputDecoration inputDecoration({
    required String hint,
    required bool focused,
    required bool hasError,
    required IconData prefixIconData,
    Widget? suffixIcon,
  }) {
    final stateColor = hasError
        ? error
        : focused
            ? brand
            : onSurfaceVariant;

    return InputDecoration(
      labelText: labelFor(hint),
      hintText: hint,
      floatingLabelBehavior: FloatingLabelBehavior.auto,
      labelStyle: text(
        size: 15,
        weight: FontWeight.w500,
        color: hasError ? error : onSurfaceVariant,
      ),
      floatingLabelStyle: text(
        size: 12,
        weight: FontWeight.w700,
        color: stateColor,
      ),
      hintStyle: text(
        size: 15,
        color: onSurfaceVariant.withValues(alpha: 0.55),
      ),
      filled: true,
      fillColor: surfaceContainerLow,
      contentPadding:
          const EdgeInsets.fromLTRB(14, 20, 14, 12),
      prefixIcon: Icon(
        prefixIconData,
        size: 18,
        color: stateColor,
      ),
      prefixIconConstraints: const BoxConstraints(
        minWidth: 40,
        minHeight: 40,
      ),
      suffixIcon: suffixIcon,

      // Sengaja TIDAK memakai errorText di sini: itu akan
      // menambah tinggi field saat validasi gagal. Slot error
      // dijaga tetap oleh SizedBox(height: 20) di tiap widget.
      enabledBorder: _outline(
        hasError ? error : outline,
        hasError ? 1.6 : 1.0,
      ),
      focusedBorder: _outline(
        hasError ? error : brand,
        1.6,
      ),
      border: _outline(hasError ? error : outline, 1.0),
    );
  }
}