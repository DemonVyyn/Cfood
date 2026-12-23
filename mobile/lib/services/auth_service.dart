import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import '../core/network/api_client.dart';

class EmailNotVerifiedException implements Exception {
  final String email;
  final String message;

  EmailNotVerifiedException({
    required this.email,
    required this.message,
  });

  @override
  String toString() => message;
}

class AuthService {
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      return Map<String, dynamic>.from(response.data as Map);
    } on DioException catch (e) {
      final data = e.response?.data;

      if (e.response?.statusCode == 403 &&
          data is Map &&
          data['needs_verification'] == true) {
        throw EmailNotVerifiedException(
          email: data['email']?.toString() ?? email,
          message: data['message']?.toString() ??
              'Email belum diverifikasi.',
        );
      }

      throw _extractError(e);
    }
  }

  Future<Map<String, dynamic>> register({
    required String role,
    required String nama,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
    String? namaToko,
    String? alamat,
    String? nomorTeleponToko,
    String? deskripsiToko,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/register',
        data: {
          'role': role,
          'nama': nama,
          'email': email,
          'phone': phone,
          'password': password,
          'password_confirmation': passwordConfirmation,
          'nama_toko': namaToko,
          'alamat': alamat,
          'nomor_telepon_toko': nomorTeleponToko,
          'deskripsi_toko': deskripsiToko,
        },
      );

      return Map<String, dynamic>.from(response.data as Map);
    } on DioException catch (e) {
      throw _extractError(e);
    }
  }

  Future<Map<String, dynamic>> verifyEmail({
    required String email,
    required String code,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/email/verify',
        data: {
          'email': email,
          'code': code,
        },
      );

      return Map<String, dynamic>.from(response.data as Map);
    } on DioException catch (e) {
      throw _extractError(e);
    }
  }

  Future<Map<String, dynamic>> resendOtp({
    required String email,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/email/resend',
        data: {
          'email': email,
        },
      );

      return Map<String, dynamic>.from(response.data as Map);
    } on DioException catch (e) {
      throw _extractError(e);
    }
  }

  Future<Map<String, dynamic>> profile(String token) async {
    final response = await ApiClient.dio.get(
      '/profile',
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
        },
      ),
    );

    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<void> logout(String token) async {
    await ApiClient.dio.post(
      '/logout',
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
        },
      ),
    );
  }

  Future<Map<String, dynamic>> updateProfile({
    required String token,
    required String nama,
    required String email,
    required String phone,
  }) async {
    try {
      final response = await ApiClient.dio.put(
        '/profile',
        data: {
          'nama': nama,
          'email': email,
          'phone': phone,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      return Map<String, dynamic>.from(response.data as Map);
    } on DioException catch (e) {
      throw _extractError(e);
    }
  }

  Future<Map<String, dynamic>> uploadProfilePhoto({
    required String token,
    required XFile file,
  }) async {
    try {
      final bytes = await file.readAsBytes();

      final formData = FormData.fromMap({
        'foto_profil': MultipartFile.fromBytes(
          bytes,
          filename: file.name,
        ),
      });

      final response = await ApiClient.dio.post(
        '/profile/photo',
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      return Map<String, dynamic>.from(response.data as Map);
    } on DioException catch (e) {
      throw _extractError(e);
    }
  }

  Future<void> changePassword({
    required String token,
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await ApiClient.dio.put(
        '/profile/password',
        data: {
          'current_password': currentPassword,
          'password': newPassword,
          'password_confirmation': newPassword,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );
    } on DioException catch (e) {
      throw _extractError(e);
    }
  }

  String _extractError(DioException e) {
    final data = e.response?.data;

    if (data is Map && data['errors'] != null) {
      final errors = data['errors'] as Map;

      if (errors.isNotEmpty) {
        final firstField = errors.values.first;

        if (firstField is List && firstField.isNotEmpty) {
          return firstField.first.toString();
        }
      }
    }

    if (data is Map && data['message'] != null) {
      return data['message'].toString();
    }

    return 'Terjadi kesalahan. Periksa koneksi dan coba kembali.';
  }
}