import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import 'auth_theme.dart';
import 'otp_verification_page.dart';
import 'login/widgets/auth_text_field.dart';
import 'login/widgets/auth_phone_field.dart';
import 'login/widgets/auth_password_field.dart';
import 'login/widgets/auth_primary_button.dart';

class RegisterPage extends StatefulWidget {
  final ValueChanged<bool>? onSwitchTab;

  const RegisterPage({
    super.key,
    this.onSwitchTab,
  });

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  String selectedRole = 'customer';

  final namaController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  final namaTokoController = TextEditingController();
  final alamatController = TextEditingController();
  final nomorTokoController = TextEditingController();
  final deskripsiTokoController = TextEditingController();

  // ===== Aturan format registrasi =====
  // Email: huruf kecil + angka, wajib @gmail.com.
  // Titik, underscore, plus, spasi, dan huruf kapital tetap ditolak.
  static final RegExp _gmailRegex =
      RegExp(r'^[a-z0-9]+@gmail\.com$');

  // No. HP: "+62" dikunci di prefixText, controller cuma
  // menyimpan TEPAT 11 angka (formatter yang membatasi).

  // Step password: besar, kecil, angka, minimal 8.
  static final RegExp _upper = RegExp(r'[A-Z]');
  static final RegExp _lower = RegExp(r'[a-z]');
  static final RegExp _digit = RegExp(r'[0-9]');

  String? _namaError;
  String? _emailError;
  String? _phoneError;
  String? _passwordError;
  String? _confirmError;
  String? _nomorTokoError;

  String? _validateEmail(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return 'Email wajib diisi';
    if (!_gmailRegex.hasMatch(value)) {
      return 'Hanya huruf kecil & angka @gmail.com';
    }
    return null;
  }

  String? _validatePhone(
    String raw, {
    String emptyMessage = 'No. HP wajib diisi',
  }) {
    final digits = AuthPhoneField.digitsOf(raw.trim());
    if (digits.isEmpty) return emptyMessage;
    if (digits.length != 11) {
      return 'Format +62 812 3456 7890';
    }
    return null;
  }

  /// Validasi saat tombol Daftar ditekan: satu pesan per step,
  /// urutannya sama dengan checklist real-time di _buildPasswordSteps.
  String? _validatePassword(String raw) {
    if (raw.isEmpty) return 'Password wajib diisi';
    if (raw.length < 8) return 'Minimal 8 karakter';
    if (!_upper.hasMatch(raw)) return 'Perlu huruf besar (A)';
    if (!_lower.hasMatch(raw)) return 'Perlu huruf kecil (a)';
    if (!_digit.hasMatch(raw)) return 'Perlu angka (1)';
    return null;
  }

  /// 4 step yang UPDATE SAAT DIKETIK (ValueListenableBuilder).
  /// Tinggi dibuat TETAP (44px) dan selalu tampil => tidak ada
  /// widget muncul/hilang yang bikin form naik-turun.
  Widget _buildPasswordSteps(String password) {
    final labels = [
      'Min. 8 karakter',
      'Huruf besar (A)',
      'Huruf kecil (a)',
      'Angka (1)',
    ];
    final oks = [
      password.length >= 8,
      _upper.hasMatch(password),
      _lower.hasMatch(password),
      _digit.hasMatch(password),
    ];

    Widget chip(String label, bool ok) {
      return Expanded(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              ok
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked,
              size: 14,
              color: ok
                  ? AuthTheme.brand
                  : AuthTheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: AuthTheme.text(
                  size: 11,
                  weight: FontWeight.w600,
                  color: ok
                      ? AuthTheme.brand
                      : AuthTheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      height: 44,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              chip(labels[0], oks[0]),
              chip(labels[1], oks[1]),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              chip(labels[2], oks[2]),
              chip(labels[3], oks[3]),
            ],
          ),
        ],
      ),
    );
  }

  /// Memakai slot error ber-tinggi-tetap yang sudah ada di
  /// AuthTextField / AuthPasswordField => tidak menggeser layout.
  void _clearErrors() {
    if (_namaError == null &&
        _emailError == null &&
        _phoneError == null &&
        _passwordError == null &&
        _confirmError == null &&
        _nomorTokoError == null) {
      return;
    }

    setState(() {
      _namaError = null;
      _emailError = null;
      _phoneError = null;
      _passwordError = null;
      _confirmError = null;
      _nomorTokoError = null;
    });
  }

  @override
  void dispose() {
    namaController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    namaTokoController.dispose();
    alamatController.dispose();
    nomorTokoController.dispose();
    deskripsiTokoController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    final auth = context.read<AuthProvider>();

    final namaError = namaController.text.trim().isEmpty
        ? 'Nama wajib diisi'
        : null;
    final emailError = _validateEmail(emailController.text);
    final phoneError = _validatePhone(phoneController.text);
    final passwordError =
        _validatePassword(passwordController.text);
    final confirmError =
        confirmController.text != passwordController.text
            ? 'Password tidak sama'
            : null;
    final nomorTokoError = selectedRole == 'mitra'
        ? _validatePhone(
            nomorTokoController.text,
            emptyMessage: 'No. toko wajib diisi',
          )
        : null;

    if (namaError != null ||
        emailError != null ||
        phoneError != null ||
        passwordError != null ||
        confirmError != null ||
        nomorTokoError != null) {
      setState(() {
        _namaError = namaError;
        _emailError = emailError;
        _phoneError = phoneError;
        _passwordError = passwordError;
        _confirmError = confirmError;
        _nomorTokoError = nomorTokoError;
      });
      return;
    }

    if (selectedRole == 'mitra' &&
        (namaTokoController.text.trim().isEmpty ||
            alamatController.text.trim().isEmpty ||
            nomorTokoController.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lengkapi informasi toko yang wajib diisi'),
        ),
      );
      return;
    }

    final email = emailController.text.trim();

    final success = await auth.register(
      role: selectedRole,
      nama: namaController.text.trim(),
      email: email,
      phone: '0${AuthPhoneField.digitsOf(phoneController.text)}',
      password: passwordController.text,
      namaToko: namaTokoController.text.trim(),
      alamat: alamatController.text.trim(),
      nomorTeleponToko:
          '0${AuthPhoneField.digitsOf(nomorTokoController.text)}',
      deskripsiToko: deskripsiTokoController.text.trim(),
    );

    if (!mounted) return;

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            auth.errorMessage ?? 'Registrasi gagal',
          ),
        ),
      );
      return;
    }

    final verified = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => OTPVerificationPage(
          email: email,
        ),
      ),
    );

    if (!mounted) return;

    if (verified == true) {
      widget.onSwitchTab?.call(true);
    }
  }

  Widget _buildRoleOption({
    required String role,
    required String title,
    required String description,
    required IconData icon,
  }) {
    final selected = selectedRole == role;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedRole = role;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected
                ? const Color(0xFFE8F8EB)
                : Colors.white,
            border: Border.all(
              color: selected
                  ? const Color(0xFF0CB52A)
                  : const Color(0xFFE0E0E0),
              width: selected ? 1.5 : 1,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 28,
                color: selected
                    ? const Color(0xFF166534)
                    : Colors.black54,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? const Color(0xFF166534)
                      : const Color(0xFF263126),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Buat Akun Baru',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF263126),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Pilih jenis akun yang ingin kamu daftarkan.',
            style: TextStyle(
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _buildRoleOption(
                role: 'customer',
                title: 'Customer',
                description: 'Beli makanan',
                icon: Icons.person_outline,
              ),
              const SizedBox(width: 12),
              _buildRoleOption(
                role: 'mitra',
                title: 'Mitra',
                description: 'Jual makanan',
                icon: Icons.storefront_outlined,
              ),
            ],
          ),
          const SizedBox(height: 20),
          AuthTextField(
            hint: 'Nama lengkap',
            icon: Icons.person_outline,
            controller: namaController,
            errorText: _namaError,
            onChanged: (_) => _clearErrors(),
          ),
          const SizedBox(height: 14),
          AuthTextField(
            hint: 'nama@gmail.com',
            icon: Icons.email_outlined,
            controller: emailController,
            errorText: _emailError,
            onChanged: (_) => _clearErrors(),
          ),
          const SizedBox(height: 14),
          AuthPhoneField(
            hint: 'Nomor telepon',
            icon: Icons.phone_outlined,
            controller: phoneController,
            errorText: _phoneError,
            onChanged: (_) => _clearErrors(),
          ),
          const SizedBox(height: 14),
          AuthPasswordField(
            hint: 'Password',
            controller: passwordController,
            errorText: _passwordError,
            onChanged: (_) => _clearErrors(),
          ),

          // ===== STEP PASSWORD: update saat diketik =====
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: passwordController,
            builder: (context, value, _) =>
                _buildPasswordSteps(value.text),
          ),

          const SizedBox(height: 14),
          AuthPasswordField(
            hint: 'Konfirmasi password',
            controller: confirmController,
            errorText: _confirmError,
            onChanged: (_) => _clearErrors(),
          ),
          if (selectedRole == 'mitra') ...[
            const SizedBox(height: 22),
            const Divider(),
            const SizedBox(height: 12),
            const Text(
              'Informasi Toko',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF263126),
              ),
            ),
            const SizedBox(height: 14),
            AuthTextField(
              hint: 'Nama toko',
              icon: Icons.store_outlined,
              controller: namaTokoController,
            ),
            const SizedBox(height: 14),
            AuthTextField(
              hint: 'Alamat toko',
              icon: Icons.location_on_outlined,
              controller: alamatController,
            ),
            const SizedBox(height: 14),
            AuthPhoneField(
              hint: 'Nomor telepon toko',
              icon: Icons.phone_outlined,
              controller: nomorTokoController,
              errorText: _nomorTokoError,
              onChanged: (_) => _clearErrors(),
            ),
            const SizedBox(height: 14),
            AuthTextField(
              hint: 'Deskripsi toko',
              icon: Icons.description_outlined,
              controller: deskripsiTokoController,
            ),
          ],
          const SizedBox(height: 24),
          AuthPrimaryButton(
            text: auth.isLoading ? 'Loading...' : 'Daftar',
            onPressed: auth.isLoading ? () {} : _handleRegister,
          ),
        ],
      ),
    );
  }
}