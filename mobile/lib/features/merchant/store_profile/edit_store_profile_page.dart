import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/merchant_provider.dart';
import '../../auth/login/widgets/auth_phone_field.dart';

class EditStoreProfilePage extends StatefulWidget {
  const EditStoreProfilePage({super.key});

  @override
  State<EditStoreProfilePage> createState() =>
      _EditStoreProfilePageState();
}

class _EditStoreProfilePageState extends State<EditStoreProfilePage> {
  static const Color darkGreen = Color(0xFF0CB52A);
  static const Color textColor = Color(0xFF263126);

  final _formKey = GlobalKey<FormState>();
  final _storeNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _isSaving = false;
  String? _phoneError;

  // ===== Aturan SAMA dengan:
  //   - register_page.dart cabang Mitra (nomor_telepon_toko)
  //   - edit_phone_page.dart (nomor HP customer)
  //   - AuthPhoneField (_PhoneFormatter)
  // +62 dikunci di prefix, controller cuma 11 angka,
  // payload ke backend selalu "081234567890".
  static String _digitsOf(String raw) =>
      AuthPhoneField.digitsOf(raw);

  /// Buang awalan dari nomor toko tersimpan
  /// (08... / 62... / +62...) supaya cocok dengan isi controller.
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

  String? _validatePhone(String raw) {
    final digits = _stripPrefix(raw);
    if (digits.isEmpty) return 'Nomor telepon wajib diisi';
    if (digits.length != 11) {
      return 'Format +62 812 3456 7890';
    }
    return null;
  }

  @override
  void initState() {
    super.initState();

    final profile = context.read<MerchantProvider>().profile;
    _storeNameController.text =
        profile?.storeName.trim() ?? '';
    _addressController.text =
        profile?.address.trim() ?? '';
    // Teks awal sudah digrup, karena _PhoneFormatter hanya jalan
    // saat ada edit, bukan saat controller diisi di initState.
    _phoneController.text =
        _group(_stripPrefix(profile?.phone.trim() ?? ''));
  }

  @override
  void dispose() {
    _storeNameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    // AuthPhoneField memakai TextField (bukan TextFormField) agar
    // formatter bisa bekerja, jadi tidak ikut _formKey.validate().
    // Dicek manual memakai aturan yang sama.
    final phoneError = _validatePhone(_phoneController.text);
    if (phoneError != null) {
      setState(() => _phoneError = phoneError);
      return;
    }

    final provider = context.read<MerchantProvider>();
    FocusScope.of(context).unfocus();

    setState(() => _isSaving = true);

    final digits = _stripPrefix(_phoneController.text);

    final success = await provider.updateProfile(
      storeName: _storeNameController.text.trim(),
      address: _addressController.text.trim(),
      // Format lokal, identik dengan nomor_telepon_toko saat registrasi.
      phone: '0$digits',
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.error ?? 'Gagal menyimpan profil toko.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    await provider.refreshDashboard();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profil toko berhasil disimpan.'),
      ),
    );

    Navigator.pop(context, true);
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: darkGreen),
      filled: true,
      fillColor: const Color(0xFFF7F9F7),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: darkGreen),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F7),
      appBar: AppBar(
        title: const Text(
          'Edit Profil Toko',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFFAF9F7),
        foregroundColor: textColor,
        elevation: 0,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Informasi Toko',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Perbarui informasi toko milikmu.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Nama Toko',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _storeNameController,
                      decoration: _inputDecoration(
                        hint: 'Masukkan nama toko',
                        icon: Icons.store_outlined,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nama toko wajib diisi';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Alamat Toko',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _addressController,
                      maxLines: 3,
                      decoration: _inputDecoration(
                        hint: 'Masukkan alamat lengkap toko',
                        icon: Icons.location_on_outlined,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Alamat toko wajib diisi';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Nomor Telepon',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    AuthPhoneField(
                      hint: 'Nomor telepon toko',
                      icon: Icons.phone_outlined,
                      controller: _phoneController,
                      errorText: _phoneError,
                      onChanged: (_) =>
                          setState(() => _phoneError = null),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveProfile,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(
                    _isSaving
                        ? 'Menyimpan...'
                        : 'Simpan Perubahan',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: darkGreen,
                    disabledBackgroundColor: Colors.grey.shade300,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}