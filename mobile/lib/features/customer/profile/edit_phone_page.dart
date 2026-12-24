import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../auth/login/widgets/auth_phone_field.dart';

class EditPhonePage extends StatefulWidget {
  const EditPhonePage({super.key});

  @override
  State<EditPhonePage> createState() => _EditPhonePageState();
}

class _EditPhonePageState extends State<EditPhonePage> {
  final _controller = TextEditingController();

  bool _isSaving = false;
  String _initialDigits = '';
  String? _phoneError;

  /// Opsi A: "+62" dikunci di prefix, controller cuma 11 angka,
  /// payload ke backend selalu "081234567890".
  static String _digitsOf(String raw) =>
      AuthPhoneField.digitsOf(raw);

  /// Buang awalan dari nomor tersimpan (08... / 62... / +62...)
  /// supaya cocok dengan isi controller AuthPhoneField.
  static String _stripPrefix(String raw) {
    final digits = _digitsOf(raw);
    if (digits.startsWith('62')) return digits.substring(2);
    if (digits.startsWith('0')) return digits.substring(1);
    return digits;
  }

  /// Kelompokkan 3/4/4, identik dengan _PhoneFormatter.
  static String _group(String digits) {
    final limited = digits.length > 11
        ? digits.substring(0, 11)
        : digits;
    final buffer = StringBuffer();
    for (var i = 0; i < limited.length; i++) {
      if (i == 3 || i == 7) buffer.write(' ');
      buffer.write(limited[i]);
    }
    return buffer.toString();
  }

  static String _display(String digits) =>
      '+62 ${_group(digits)}';

  String? _validatePhone(String raw) {
    final digits = _stripPrefix(raw);
    if (digits.isEmpty) return 'No. HP wajib diisi';
    if (digits.length != 11) {
      return 'Format +62 812 3456 7890';
    }
    return null;
  }

  @override
  void initState() {
    super.initState();

    final user = context.read<AuthProvider>().user;

    _initialDigits = _stripPrefix(user?.phone.trim() ?? '');
    // Teks awal sudah digrup, karena _PhoneFormatter hanya jalan
    // saat ada edit, bukan saat controller diisi di initState.
    _controller.text = _group(_initialDigits);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _confirmSave() async {
    if (_isSaving) return;

    final error = _validatePhone(_controller.text);
    if (error != null) {
      setState(() => _phoneError = error);
      return;
    }

    final digits = _stripPrefix(_controller.text);
    if (digits == _initialDigits) return;

    FocusScope.of(context).unfocus();

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceContainerLowest,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Konfirmasi Perubahan Nomor HP',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Apakah Anda yakin ingin mengubah nomor HP?',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Nomor HP saat ini',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _initialDigits.isEmpty
                    ? '-'
                    : _display(_initialDigits),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Nomor HP baru',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _display(digits),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: Text(
                'Batal',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.ctaGreen,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'Ya, Simpan',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w700,
                  color: AppColors.onPrimary,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    await _save();
  }

  Future<void> _save() async {
    if (_isSaving) return;

    final auth = context.read<AuthProvider>();
    final user = auth.user;

    if (user == null) return;

    final digits = _stripPrefix(_controller.text);
    if (digits == _initialDigits) return;

    setState(() => _isSaving = true);

    // Format lokal, sama persis dengan register_page.dart dan
    // UserSeeder (081111111111) => unique check tetap efektif.
    final success = await auth.updateProfile(
      nama: user.nama,
      email: user.email,
      phone: '0$digits',
    );

    if (!mounted) return;

    setState(() => _isSaving = false);

    if (!success) {
      _showMessage(
        auth.errorMessage ?? 'Gagal memperbarui nomor HP.',
        isError: true,
      );
      return;
    }

    _showMessage('Nomor HP berhasil diperbarui');

    Navigator.pop(context);
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.plusJakartaSans(
            color: Colors.white,
          ),
        ),
        backgroundColor: isError
            ? AppColors.error
            : AppColors.ctaGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasChanges =
        _stripPrefix(_controller.text) != _initialDigits;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nomor HP',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    AuthPhoneField(
                      hint: 'Nomor telepon',
                      icon: Icons.phone_outlined,
                      controller: _controller,
                      errorText: _phoneError,
                      onChanged: (_) =>
                          setState(() => _phoneError = null),
                    ),
                    const SizedBox(height: 24),
                    _buildSaveButton(hasChanges),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back,
                size: 20,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Ubah Nomor HP',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton(bool hasChanges) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: (_isSaving || !hasChanges)
            ? null
            : _confirmSave,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.ctaGreen,
          disabledBackgroundColor:
              AppColors.surfaceContainerHighest,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isSaving
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.onPrimary,
                ),
              )
            : Text(
                'Simpan',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onPrimary,
                ),
              ),
      ),
    );
  }
}