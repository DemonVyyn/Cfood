import 'dart:async';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/storage/storage_service.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? user;

  bool isLoading = false;
  String? errorMessage;

  bool needsEmailVerification = false;
  String? pendingVerificationEmail;

  bool get isLoggedIn => user != null;

  // ---------- LOGIN ----------

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      isLoading = true;
      errorMessage = null;
      needsEmailVerification = false;
      pendingVerificationEmail = null;
      notifyListeners();

      final response = await _authService.login(
        email: email,
        password: password,
      );

      final newUser = UserModel.fromJson(response['user']);

      await StorageService.saveToken(response['token']);
      await StorageService.saveUser(newUser);

      user = newUser;

      return true;
    } on EmailNotVerifiedException catch (e) {
      needsEmailVerification = true;
      pendingVerificationEmail = e.email;
      errorMessage = e.message;
      return false;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ---------- REGISTER ----------

  Future<bool> register({
    required String role,
    required String nama,
    required String email,
    required String phone,
    required String password,
    String? namaToko,
    String? alamat,
    String? nomorTeleponToko,
    String? deskripsiToko,
  }) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final response = await _authService.register(
        role: role,
        nama: nama,
        email: email,
        phone: phone,
        password: password,
        passwordConfirmation: password,
        namaToko: namaToko,
        alamat: alamat,
        nomorTeleponToko: nomorTeleponToko,
        deskripsiToko: deskripsiToko,
      );

      if (response['success'] != true) {
        errorMessage = response['message']?.toString() ??
            'Registrasi gagal.';
        return false;
      }

      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ---------- VERIFY EMAIL ----------

  Future<bool> verifyEmail({
    required String email,
    required String code,
  }) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final response = await _authService.verifyEmail(
        email: email,
        code: code,
      );

      if (response['success'] != true) {
        errorMessage = response['message']?.toString() ??
            'Verifikasi email gagal.';
        return false;
      }

      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ---------- RESEND OTP ----------

  Future<bool> resendOtp({
    required String email,
  }) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final response = await _authService.resendOtp(
        email: email,
      );

      if (response['success'] != true) {
        errorMessage = response['message']?.toString() ??
            'Gagal mengirim ulang OTP.';
        return false;
      }

      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ---------- CHECK LOGIN ----------

  Future<bool> checkLogin() async {
    try {
      final token = await StorageService.getToken();

      if (token == null || token.isEmpty) {
        user = null;
        return false;
      }

      final savedUser = await StorageService.getUser();

      if (savedUser == null) {
        user = null;
        return false;
      }

      user = savedUser;
      notifyListeners();

      unawaited(refreshProfile());

      return true;
    } catch (e) {
      debugPrint('CHECK LOGIN ERROR: $e');
      user = null;
      return false;
    }
  }

  Future<String> _requireToken() async {
    final token = await StorageService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception(
        'Sesi login berakhir. Silakan login kembali.',
      );
    }

    return token;
  }

  // ---------- UPDATE PROFIL ----------

  Future<bool> updateProfile({
    required String nama,
    required String email,
    required String phone,
  }) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final token = await _requireToken();

      final response = await _authService.updateProfile(
        token: token,
        nama: nama,
        email: email,
        phone: phone,
      );

      final updated = UserModel.fromJson(
        Map<String, dynamic>.from(
          response['user'] as Map,
        ),
      );

      await StorageService.saveUser(updated);
      user = updated;

      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshProfile() async {
    try {
      final token = await _requireToken();

      final response = await _authService.profile(token);

      final updated = UserModel.fromJson(
        Map<String, dynamic>.from(
          response['user'] as Map,
        ),
      );

      await StorageService.saveUser(updated);
      user = updated;

      notifyListeners();
    } catch (e) {
      debugPrint('REFRESH PROFILE ERROR: $e');
    }
  }

  // ---------- UPDATE FOTO ----------

  Future<bool> updatePhoto(XFile file) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final token = await _requireToken();

      final response = await _authService.uploadProfilePhoto(
        token: token,
        file: file,
      );

      final updated = UserModel.fromJson(
        Map<String, dynamic>.from(
          response['user'] as Map,
        ),
      );

      await StorageService.saveUser(updated);
      user = updated;

      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ---------- CHANGE PASSWORD ----------

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final token = await _requireToken();

      await _authService.changePassword(
        token: token,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ---------- LOGOUT ----------

  Future<void> logout() async {
    final token = await StorageService.getToken();

    if (token != null) {
      try {
        await _authService.logout(token);
      } catch (e) {
        debugPrint('LOGOUT API ERROR: $e');
      }
    }

    await StorageService.clearToken();
    await StorageService.clearUser();

    user = null;

    notifyListeners();
  }
}