<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\ChangePasswordRequest;
use App\Http\Requests\LoginRequest;
use App\Http\Requests\RegisterRequest;
use App\Http\Requests\UpdateProfileRequest;
use App\Models\User;
use App\Models\Mitra;
use App\Services\AuditTrail;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;
use App\Services\EmailOtpService;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    /**
     * Registrasi pengguna.
     * Password di-hash sebelum disimpan ke database.
     */

public function register(RegisterRequest $request)
{
    $result = DB::transaction(function () use ($request) {
        $existingUser = User::where('email', $request->email)
            ->lockForUpdate()
            ->first();

        // Email yang sudah terverifikasi tidak boleh digunakan ulang.
        if ($existingUser && $existingUser->email_verified_at !== null) {
            return [
                'error' => 'Email sudah terdaftar dan terverifikasi.',
                'status' => 422,
            ];
        }

        if ($existingUser) {
            $verification = DB::table('email_verifications')
                ->where('user_id', $existingUser->id)
                ->lockForUpdate()
                ->first();

            if ($verification && $verification->locked_until) {
                $lockedUntil = \Carbon\Carbon::parse(
                    $verification->locked_until
                );

                if ($lockedUntil->isFuture()) {
                    $minutes = max(
                        1,
                        (int) ceil(now()->diffInSeconds($lockedUntil) / 60)
                    );

                    return [
                        'error' => "Terlalu banyak percobaan OTP. Coba registrasi kembali dalam {$minutes} menit.",
                        'status' => 429,
                    ];
                }

                // Masa penguncian sudah berakhir.
                // Hapus data mitra dan akun lama yang belum terverifikasi.
                Mitra::where('user_id', $existingUser->id)->delete();
                $existingUser->delete();

                $existingUser = null;
            } elseif ($verification && $verification->attempts >= 5) {
                // Pengamanan untuk data lama yang belum memiliki locked_until.
                DB::table('email_verifications')
                    ->where('user_id', $existingUser->id)
                    ->update([
                        'locked_until' => now()->addHours(24),
                        'updated_at' => now(),
                    ]);

                return [
                    'error' => 'Batas percobaan OTP tercapai. Email dikunci selama 24 jam.',
                    'status' => 429,
                ];
            }
        }

        // Jika akun lama masih bisa digunakan, role tidak boleh berubah.
        if (
            $existingUser &&
            $existingUser->role !== $request->role
        ) {
            return [
                'error' => 'Role tidak dapat diubah saat melanjutkan verifikasi email.',
                'status' => 422,
            ];
        }

        // Pastikan nomor telepon tidak dipakai pengguna lain.
        $phoneQuery = User::where('phone', $request->phone);

        if ($existingUser) {
            $phoneQuery->where('id', '!=', $existingUser->id);
        }

        if ($phoneQuery->exists()) {
            return [
                'error' => 'Nomor telepon sudah terdaftar.',
                'status' => 422,
            ];
        }

        if ($existingUser) {
            // Gunakan akun lama, jangan membuat akun baru.
            $existingUser->update([
                'nama' => $request->nama,
                'phone' => $request->phone,
                'password' => Hash::make($request->password),
            ]);

            $user = $existingUser;

            if ($request->role === 'mitra') {
                Mitra::updateOrCreate(
                    ['user_id' => $user->id],
                    [
                        'nama_toko' => $request->nama_toko,
                        'deskripsi_toko' => $request->deskripsi_toko,
                        'alamat' => $request->alamat,
                        'nomor_telepon' => $request->nomor_telepon_toko,
                        'status_verifikasi' => 'pending',
                    ]
                );
            }
        } else {
            $user = User::create([
                'nama' => $request->nama,
                'email' => $request->email,
                'phone' => $request->phone,
                'password' => Hash::make($request->password),
                'role' => $request->role,
                'status' => 'active',
            ]);

            if ($request->role === 'mitra') {
                Mitra::create([
                    'user_id' => $user->id,
                    'nama_toko' => $request->nama_toko,
                    'deskripsi_toko' => $request->deskripsi_toko,
                    'alamat' => $request->alamat,
                    'nomor_telepon' => $request->nomor_telepon_toko,
                    'status_verifikasi' => 'pending',
                ]);
            }
        }

        return [
            'user' => $user,
        ];
    });

    if (isset($result['error'])) {
        return response()->json([
            'success' => false,
            'message' => $result['error'],
        ], $result['status']);
    }

    $user = $result['user'];
    $otpSent = false;

    try {
        app(EmailOtpService::class)->send($user);
        $otpSent = true;
    } catch (\Throwable $e) {
        report($e);
    }

    return response()->json([
        'success' => true,
        'message' => $otpSent
            ? 'Registrasi berhasil. Kode OTP telah dikirim ke email.'
            : 'Akun belum terverifikasi. OTP belum terkirim. Silakan coba kirim ulang.',
        'otp_sent' => $otpSent,
        'email' => $user->email,
    ], 201);
}


/**
 * Memverifikasi email menggunakan kode OTP.
 */
public function verifyEmail(Request $request)
{
    $validated = $request->validate([
        'email' => ['required', 'email'],
        'code' => ['required', 'digits:6'],
    ]);

    $user = User::where('email', $validated['email'])->first();

    if (!$user) {
        return response()->json([
            'success' => false,
            'message' => 'Email atau kode OTP tidak valid.',
        ], 422);
    }

    if ($user->email_verified_at !== null) {
        return response()->json([
            'success' => true,
            'message' => 'Email sudah terverifikasi.',
        ]);
    }

    try {
        app(EmailOtpService::class)->verify(
            $user,
            $validated['code']
        );

        return response()->json([
            'success' => true,
            'message' => 'Email berhasil diverifikasi. Silakan login.',
        ]);
    } catch (\RuntimeException $e) {
        return response()->json([
            'success' => false,
            'message' => $e->getMessage(),
        ], 422);
    } catch (\Throwable $e) {
        report($e);

        return response()->json([
            'success' => false,
            'message' => 'Terjadi kesalahan saat memverifikasi email.',
        ], 500);
    }
}

public function resendOtp(Request $request)
{
    $validated = $request->validate([
        'email' => ['required', 'email'],
    ]);

    $user = User::where('email', $validated['email'])->first();

    if (!$user || $user->email_verified_at !== null) {
        return response()->json([
            'success' => true,
            'message' => 'Jika email terdaftar dan belum diverifikasi, kode OTP akan dikirim.',
        ]);
    }

    try {
        app(EmailOtpService::class)->send($user);

        return response()->json([
            'success' => true,
            'message' => 'Kode OTP berhasil dikirim ulang.',
        ]);
    } catch (\RuntimeException $e) {
        return response()->json([
            'success' => false,
            'message' => $e->getMessage(),
        ], 429);
    } catch (\Throwable $e) {
        report($e);

        return response()->json([
            'success' => false,
            'message' => 'Email OTP gagal dikirim. Silakan coba kembali.',
        ], 500);
    }
}

    /**
     * Login pengguna.
     * Password diverifikasi menggunakan Hash::check().
     */
    public function login(LoginRequest $request)
    {
        $user = User::where('email', $request->email)->first();

        if (
            !$user ||
            !Hash::check($request->password, $user->password)
        ) {
            return response()->json([
                'success' => false,
                'message' => 'Email atau password salah',
            ], 401);
        }

        if ($user->email_verified_at === null) {
    return response()->json([
        'success' => false,
        'message' => 'Email belum diverifikasi. Silakan verifikasi email terlebih dahulu.',
        'needs_verification' => true,
        'email' => $user->email,
    ], 403);
}

        $user->update([
            'last_login' => now(),
        ]);

        $token = $user
            ->createToken('mobile-token')
            ->plainTextToken;

        return response()->json([
            'success' => true,
            'message' => 'Login berhasil',
            'token' => $token,
            'user' => $user,
        ]);
    }

    /**
     * Menampilkan profil pengguna yang sedang login.
     */
    public function profile(Request $request)
    {
        return response()->json([
            'success' => true,
            'user' => $request->user(),
        ]);
    }

    /**
     * Memperbarui nama, email, dan nomor HP pengguna.
     */
    public function update(UpdateProfileRequest $request)
    {
        $user = $request->user();

        $user->fill(
            $request->only(['nama', 'email', 'phone'])
        )->save();

        AuditTrail::record(
            'update_profile',
            $user,
            'success',
            'Customer memperbarui data profil.'
        );

        return response()->json([
            'success' => true,
            'message' => 'Profil berhasil diperbarui.',
            'user' => $user->fresh(),
        ]);
    }

    /**
     * Mengunggah foto profil baru ke storage publik.
     */
    public function updatePhoto(Request $request)
    {
        $request->validate([
            'foto_profil' => [
                'required',
                'image',
                'mimes:jpg,jpeg,png',
                'max:2048',
            ],
        ]);

        $user = $request->user();

        if (
            $user->foto_profil &&
            Storage::disk('public')->exists($user->foto_profil)
        ) {
            Storage::disk('public')->delete($user->foto_profil);
        }

        $path = $request->file('foto_profil')
            ->store('profil', 'public');

        $user->foto_profil = $path;
        $user->save();

        AuditTrail::record(
            'update_profile_photo',
            $user,
            'success',
            'Customer memperbarui foto profil.'
        );

        return response()->json([
            'success' => true,
            'message' => 'Foto profil berhasil diperbarui.',
            'user' => $user->fresh(),
        ]);
    }

    /**
     * Mengubah kata sandi pengguna.
     */
    public function changePassword(ChangePasswordRequest $request)
    {
        $user = $request->user();

        if (
            !Hash::check(
                $request->current_password,
                $user->password
            )
        ) {
            return response()->json([
                'success' => false,
                'message' => 'Kata sandi saat ini tidak sesuai.',
            ], 422);
        }

        if (Hash::check($request->password, $user->password)) {
            return response()->json([
                'success' => false,
                'message' => 'Kata sandi baru tidak boleh sama dengan kata sandi saat ini.',
            ], 422);
        }

        $currentTokenId = $user->currentAccessToken()?->id;

        DB::transaction(function () use ($user, $request, $currentTokenId) {
            $user->update([
                'password' => Hash::make($request->password),
            ]);

            // Cabut token perangkat lain, biarkan perangkat ini tetap login.
            if ($currentTokenId) {
                $user->tokens()
                    ->where('id', '!=', $currentTokenId)
                    ->delete();
            }

            AuditTrail::record(
                'change_password',
                $user,
                'success',
                'Customer mengubah kata sandi akun.'
            );
        });

        return response()->json([
            'success' => true,
            'message' => 'Kata sandi berhasil diubah.',
        ]);
    }

    /**
     * Logout pengguna.
     */
    public function logout(Request $request)
    {
        $request->user()
            ->currentAccessToken()
            ->delete();

        return response()->json([
            'success' => true,
            'message' => 'Logout berhasil',
        ]);
    }
}
