import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';

class EditNamePage extends StatefulWidget {
  const EditNamePage({super.key});

  @override
  State<EditNamePage> createState() => _EditNamePageState();
}

class _EditNamePageState extends State<EditNamePage> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  bool _isSaving = false;
  String _initialValue = '';

  @override
  void initState() {
    super.initState();

    final user = context.read<AuthProvider>().user;

    _initialValue = user?.nama.trim() ?? '';
    _controller.text = _initialValue;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ---------- DETEKSI PERUBAHAN ----------

  bool get _hasChanges {
    return _controller.text.trim() != _initialValue;
  }

  void _onNameChanged(String value) {
    setState(() {});
  }

  // ---------- VALIDASI ----------

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama lengkap wajib diisi';
    }

    return null;
  }

  // ---------- KONFIRMASI PERUBAHAN ----------

  Future<void> _confirmSave() async {
    if (_isSaving || !_hasChanges) return;

    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    final newName = _controller.text.trim();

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
            'Konfirmasi Perubahan',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Apakah Anda yakin ingin mengubah nama lengkap?',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  color: AppColors.onSurface,
                ),
              ),

              const SizedBox(height: 16),

              Text(
                'Nama sebelumnya',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                _initialValue,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  color: AppColors.onSurface,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'Nama baru',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                newName,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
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
                  fontSize: 14,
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
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onPrimary,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (confirmed == true) {
      await _save();
    }
  }

  // ---------- SIMPAN NAMA ----------

  Future<void> _save() async {
    if (_isSaving || !_hasChanges) return;

    final auth = context.read<AuthProvider>();
    final user = auth.user;

    if (user == null) return;

    setState(() => _isSaving = true);

    final success = await auth.updateProfile(
      nama: _controller.text.trim(),
      email: user.email,
      phone: user.phone,
    );

    if (!mounted) return;

    setState(() => _isSaving = false);

    if (!success) {
      _showMessage(
        auth.errorMessage ?? 'Gagal memperbarui nama.',
        isError: true,
      );

      return;
    }

    _showMessage('Nama berhasil diperbarui');

    Navigator.pop(context);
  }

  // ---------- SNACKBAR ----------

  void _showMessage(
    String message, {
    bool isError = false,
  }) {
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

  // ---------- TAMPILAN ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),

            // Form
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  16,
                  16,
                  24,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      // Label
                      Text(
                        'Nama Lengkap',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          height: 20 / 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurface,
                        ),
                      ),

                      const SizedBox(height: 6),

                      // Input Nama
                      _buildField(
                        controller: _controller,
                        hint: 'Masukkan nama lengkap',
                        icon: Icons.person,
                        validator: _validateName,
                        onChanged: _onNameChanged,
                      ),

                      const SizedBox(height: 24),

                      // Tombol Simpan
                      _buildSaveButton(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- HEADER ----------

  Widget _buildHeader() {
    return Container(
      color: AppColors.surface,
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
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ],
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
            'Ubah Nama',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 22,
              height: 28 / 22,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.3,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  // ---------- INPUT FIELD ----------

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    ValueChanged<String>? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          color: AppColors.outline,
        ),

        prefixIcon: Icon(
          icon,
          size: 18,
          color: AppColors.onSurfaceVariant,
        ),

        filled: true,
        fillColor: AppColors.surfaceContainerLow,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.outlineVariant.withValues(
              alpha: 0.4,
            ),
          ),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.outlineVariant.withValues(
              alpha: 0.4,
            ),
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.primary,
            width: 2,
          ),
        ),

        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.error,
            width: 1.2,
          ),
        ),

        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.error,
            width: 1.5,
          ),
        ),

        errorStyle: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          height: 1.5,
          color: AppColors.error,
          fontWeight: FontWeight.w500,
        ),
      ),

      style: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        color: AppColors.onSurface,
      ),
    );
  }

  // ---------- TOMBOL SIMPAN ----------

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: (_isSaving || !_hasChanges)
            ? null
            : _confirmSave,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.ctaGreen,
          disabledBackgroundColor:
              AppColors.surfaceContainerHighest,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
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
                  height: 20 / 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onPrimary,
                ),
              ),
      ),
    );
  }
}
