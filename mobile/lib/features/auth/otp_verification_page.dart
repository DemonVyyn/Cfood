
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';

enum FeedbackType {
  success,
  error,
  info,
}

class OTPVerificationPage extends StatefulWidget {
  final String email;

  const OTPVerificationPage({
    super.key,
    required this.email,
  });

  @override
  State<OTPVerificationPage> createState() =>
      _OTPVerificationPageState();
}

class _OTPVerificationPageState
    extends State<OTPVerificationPage> {
  final TextEditingController codeController =
      TextEditingController();

  Timer? _timer;

  int _remainingSeconds = 60;

  bool _canResend = false;
  bool _isVerifying = false;
  bool _isResending = false;

  String? _feedbackMessage;
  FeedbackType? _feedbackType;

  bool get _isBusy => _isVerifying || _isResending;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    codeController.dispose();
    super.dispose();
  }

  void _showFeedback(
    String message,
    FeedbackType type,
  ) {
    if (!mounted) return;

    setState(() {
      _feedbackMessage = message;
      _feedbackType = type;
    });
  }

  void _clearFeedback() {
    if (!mounted) return;

    setState(() {
      _feedbackMessage = null;
      _feedbackType = null;
    });
  }

  void _startCountdown() {
    _timer?.cancel();

    setState(() {
      _remainingSeconds = 60;
      _canResend = false;
    });

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        if (_remainingSeconds <= 1) {
          timer.cancel();

          setState(() {
            _remainingSeconds = 0;
            _canResend = true;
          });
        } else {
          setState(() {
            _remainingSeconds--;
          });
        }
      },
    );
  }

  Color _feedbackColor() {
    switch (_feedbackType) {
      case FeedbackType.success:
        return const Color(0xFF166534);

      case FeedbackType.error:
        return const Color(0xFFB42318);

      case FeedbackType.info:
        return const Color(0xFF175CD3);

      default:
        return Colors.transparent;
    }
  }

  Color _feedbackBackground() {
    switch (_feedbackType) {
      case FeedbackType.success:
        return const Color(0xFFDCFCE7);

      case FeedbackType.error:
        return const Color(0xFFFEE4E2);

      case FeedbackType.info:
        return const Color(0xFFEFF8FF);

      default:
        return Colors.transparent;
    }
  }

  IconData _feedbackIcon() {
    switch (_feedbackType) {
      case FeedbackType.success:
        return Icons.check_circle_outline;

      case FeedbackType.error:
        return Icons.error_outline;

      case FeedbackType.info:
        return Icons.info_outline;

      default:
        return Icons.info_outline;
    }
  }

  Widget _buildFeedback() {
    if (_feedbackMessage == null ||
        _feedbackType == null) {
      return const SizedBox.shrink();
    }

    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _feedbackBackground(),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _feedbackColor().withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              _feedbackIcon(),
              color: _feedbackColor(),
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _feedbackMessage!,
                style: TextStyle(
                  color: _feedbackColor(),
                  fontSize: 13,
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _verifyOtp() async {
    if (_isBusy) return;

    final code = codeController.text.trim();

    if (code.isEmpty) {
      _showFeedback(
        'Kode OTP belum diisi. Masukkan kode yang dikirim ke email Anda.',
        FeedbackType.error,
      );
      return;
    }

    if (code.length != 6) {
      _showFeedback(
        'Kode OTP harus terdiri dari 6 digit angka.',
        FeedbackType.error,
      );
      return;
    }

    setState(() {
      _isVerifying = true;
    });

    _showFeedback(
      'Sedang memverifikasi kode OTP. Mohon tunggu.',
      FeedbackType.info,
    );

    final auth = context.read<AuthProvider>();

    try {
      final success = await auth.verifyEmail(
        email: widget.email,
        code: code,
      );

      if (!mounted) return;

      if (success) {
        _showFeedback(
          'Email berhasil diverifikasi. Anda akan diarahkan ke halaman login.',
          FeedbackType.success,
        );

        await Future.delayed(
          const Duration(milliseconds: 900),
        );

        if (!mounted) return;

        Navigator.pop(context, true);
      } else {
        _showFeedback(
          auth.errorMessage ??
              'Verifikasi gagal. Periksa kembali kode OTP Anda.',
          FeedbackType.error,
        );
      }
    } catch (e) {
      if (!mounted) return;

      _showFeedback(
        'Terjadi gangguan saat memverifikasi email. Periksa koneksi dan coba kembali.',
        FeedbackType.error,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isVerifying = false;
        });
      }
    }
  }

  Future<void> _resendOtp() async {
    if (!_canResend || _isBusy) return;

    setState(() {
      _isResending = true;
    });

    _showFeedback(
      'Sedang mengirim ulang kode OTP ke email Anda.',
      FeedbackType.info,
    );

    final auth = context.read<AuthProvider>();

    try {
      final success = await auth.resendOtp(
        email: widget.email,
      );

      if (!mounted) return;

      if (success) {
        codeController.clear();

        _startCountdown();

        _showFeedback(
          'Kode OTP baru berhasil dikirim. Periksa inbox atau folder spam email Anda.',
          FeedbackType.success,
        );
      } else {
        _showFeedback(
          auth.errorMessage ??
              'Kode OTP gagal dikirim. Silakan coba kembali.',
          FeedbackType.error,
        );
      }
    } catch (e) {
      if (!mounted) return;

      _showFeedback(
        'Tidak dapat mengirim OTP. Periksa koneksi internet dan coba kembali.',
        FeedbackType.error,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isResending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F8F8),
        elevation: 0,
        foregroundColor: const Color(0xFF263126),
        title: const Text('Verifikasi Email'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Card(
              color: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.mark_email_read_outlined,
                      size: 72,
                      color: Color(0xFF0CB52A),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Verifikasi Email Anda',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF263126),
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Masukkan kode OTP 6 digit yang telah kami kirim ke alamat email:',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.black54,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      widget.email,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF166534),
                      ),
                    ),

                    const SizedBox(height: 28),

                    TextField(
                      controller: codeController,
                      enabled: !_isBusy,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      maxLength: 6,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 12,
                      ),
                      decoration: InputDecoration(
                        hintText: '000000',
                        counterText: '',
                        filled: true,
                        fillColor: const Color(0xFFF8F8F8),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF0CB52A),
                            width: 2,
                          ),
                        ),
                      ),
                      onChanged: (_) {
                        _clearFeedback();
                      },
                    ),

                    const SizedBox(height: 16),

                    // Feedback ditampilkan secara permanen
                    // sampai ada tindakan atau feedback baru.
                    _buildFeedback(),

                    const SizedBox(height: 20),

                    SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isBusy
                            ? null
                            : _verifyOtp,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0CB52A),
                          disabledBackgroundColor:
                              Colors.grey.shade300,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isVerifying
                            ? const Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  Text('Memverifikasi...'),
                                ],
                              )
                            : const Text(
                                'Verifikasi OTP',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      _canResend
                          ? 'Anda dapat meminta kode OTP baru.'
                          : 'Kirim ulang kode dalam $_remainingSeconds detik',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 4),

                    TextButton(
                      onPressed: _canResend && !_isBusy
                          ? _resendOtp
                          : null,
                      child: _isResending
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF166534),
                              ),
                            )
                          : const Text(
                              'Kirim Ulang OTP',
                              style: TextStyle(
                                color: Color(0xFF166534),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Periksa juga folder Spam jika email belum ditemukan.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black45,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
