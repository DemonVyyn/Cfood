import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import 'otp_verification_page.dart';
import 'login/widgets/auth_text_field.dart';
import 'login/widgets/auth_password_field.dart';
import 'login/widgets/auth_primary_button.dart';

class LoginPage extends StatefulWidget {
  final ValueChanged<bool>? onSwitchTab;

  const LoginPage({
    super.key,
    this.onSwitchTab,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  String? _emailError;
  String? _passwordError;
  String? _credentialError;

  void _clearErrors() {
    if (_emailError == null &&
        _passwordError == null &&
        _credentialError == null) {
      return;
    }

    setState(() {
      _emailError = null;
      _passwordError = null;
      _credentialError = null;
    });
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final auth = context.read<AuthProvider>();

    final email = emailController.text.trim();
    final password = passwordController.text;

    setState(() {
      _emailError = null;
      _passwordError = null;
      _credentialError = null;
    });

    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    String? emailError;

    if (email.isEmpty) {
      emailError = 'Email wajib diisi';
    } else if (!emailRegex.hasMatch(email)) {
      emailError = 'Format email tidak valid. Contoh: nama@gmail.com';
    }

    final passwordError =
        password.isEmpty ? 'Kata sandi wajib diisi' : null;

    if (emailError != null || passwordError != null) {
      setState(() {
        _emailError = emailError;
        _passwordError = passwordError;
      });
      return;
    }

    final success = await auth.login(
      email: email,
      password: password,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Login berhasil'),
          backgroundColor: Color(0xFF166534),
          behavior: SnackBarBehavior.floating,
        ),
      );

      await Future<void>.delayed(
        const Duration(milliseconds: 900),
      );

      if (!mounted) return;

      Navigator.of(context).pushNamedAndRemoveUntil(
        auth.user?.role == 'mitra' ? '/merchant' : '/home',
        (route) => false,
      );
    } else if (auth.needsEmailVerification) {
      final verificationEmail =
          auth.pendingVerificationEmail ?? email;

      final verified = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => OTPVerificationPage(
            email: verificationEmail,
          ),
        ),
      );

      if (!mounted) return;

      if (verified == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Email berhasil diverifikasi. Silakan login.',
            ),
            backgroundColor: Color(0xFF166534),
          ),
        );
      }
    } else {
      setState(() {
        _credentialError =
            auth.errorMessage ?? 'Email dan kata sandi anda salah';
      });
    }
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
            'Selamat Datang Kembali',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF263126),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Masuk ke akun CFood kamu.',
            style: TextStyle(
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 18),
          AuthTextField(
            hint: 'nama@gmail.com',
            icon: Icons.email,
            controller: emailController,
            isError: _emailError != null ||
                _credentialError != null,
            errorText: _emailError,
            onChanged: (_) => _clearErrors(),
          ),
          const SizedBox(height: 16),
          AuthPasswordField(
            hint: 'Password',
            controller: passwordController,
            isError: _passwordError != null ||
                _credentialError != null,
            errorText: _credentialError ?? _passwordError,
            onChanged: (_) => _clearErrors(),
          ),
          const SizedBox(height: 20),
          AuthPrimaryButton(
            text: auth.isLoading ? 'Loading...' : 'Masuk',
            onPressed: auth.isLoading ? () {} : _handleLogin,
          ),
        ],
      ),
    );
  }
}