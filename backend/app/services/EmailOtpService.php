<?php

namespace App\Services;

use App\Models\User;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Mail;
use RuntimeException;

class EmailOtpService
{
    public function send(User $user): void
    {
        if ($user->email_verified_at !== null) {
            throw new RuntimeException('Email sudah terverifikasi.');
        }

        $now = now();

        $verification = DB::table('email_verifications')
            ->where('user_id', $user->id)
            ->first();

        $attempts = $verification?->attempts ?? 0;

        if ($verification?->locked_until) {
            $lockedUntil = Carbon::parse($verification->locked_until);

            if ($lockedUntil->isFuture()) {
                $minutes = max(1, (int) ceil($now->diffInSeconds($lockedUntil) / 60));

                throw new RuntimeException(
                    "Terlalu banyak percobaan OTP. Coba registrasi kembali dalam {$minutes} menit."
                );
            }
        }

        if ($attempts >= 5) {
            $lockedUntil = $now->copy()->addHours(24);

            DB::table('email_verifications')
                ->where('user_id', $user->id)
                ->update([
                    'locked_until' => $lockedUntil,
                    'updated_at' => $now,
                ]);

            throw new RuntimeException(
                'Batas percobaan OTP tercapai. Email dikunci selama 24 jam.'
            );
        }

        $lastSent = $verification?->last_sent_at
            ? Carbon::parse($verification->last_sent_at)
            : null;

        if ($lastSent && $lastSent->diffInSeconds($now) < 60) {
            throw new RuntimeException(
                'Tunggu 60 detik sebelum meminta OTP kembali.'
            );
        }

        $windowStarted = $verification?->resend_window_started_at
            ? Carbon::parse($verification->resend_window_started_at)
            : null;

        $resendCount = $verification?->resend_count ?? 0;

        if (!$windowStarted || $windowStarted->diffInHours($now) >= 1) {
            $resendCount = 0;
            $windowStarted = $now;
        }

        if ($resendCount >= 5) {
            throw new RuntimeException(
                'Batas pengiriman OTP tercapai. Coba kembali satu jam lagi.'
            );
        }

        $resendCount++;

        $code = (string) random_int(100000, 999999);

        DB::table('email_verifications')->updateOrInsert(
            ['user_id' => $user->id],
            [
                'code_hash' => Hash::make($code),
                'expires_at' => $now->copy()->addMinutes(5),
                'attempts' => $attempts,
                'last_sent_at' => $now,
                'resend_count' => $resendCount,
                'resend_window_started_at' => $windowStarted,
                'locked_until' => null,
                'created_at' => $verification?->created_at ?? $now,
                'updated_at' => $now,
            ]
        );

        try {
            Mail::raw(
                "Kode verifikasi email CFood Anda adalah: {$code}\n\n"
                . "Kode berlaku selama 5 menit.\n"
                . "Jangan bagikan kode ini kepada siapa pun.",
                function ($message) use ($user) {
                    $message
                        ->to($user->email)
                        ->subject('Kode Verifikasi Email CFood');
                }
            );
        } catch (\Throwable $e) {
            report($e);

            throw new RuntimeException(
                'Email OTP gagal dikirim. Silakan coba kembali.'
            );
        }
    }


public function verify(User $user, string $code): void
{
    $error = DB::transaction(function () use ($user, $code) {
        $verification = DB::table('email_verifications')
            ->where('user_id', $user->id)
            ->lockForUpdate()
            ->first();

        if (!$verification) {
            return 'Kode OTP tidak ditemukan. Silakan minta kode baru.';
        }

        if ($verification->locked_until) {
            $lockedUntil = Carbon::parse($verification->locked_until);

            if ($lockedUntil->isFuture()) {
                return 'Batas percobaan OTP tercapai. Email dikunci selama 24 jam.';
            }
        }

        if ($verification->attempts >= 5) {
            DB::table('email_verifications')
                ->where('user_id', $user->id)
                ->update([
                    'locked_until' => now()->addHours(24),
                    'updated_at' => now(),
                ]);

            return 'Batas percobaan OTP tercapai. Email dikunci selama 24 jam.';
        }

        if (Carbon::parse($verification->expires_at)->isPast()) {
            return 'Kode OTP sudah kedaluwarsa. Silakan minta kode baru.';
        }

        if (!Hash::check($code, $verification->code_hash)) {
            $attempts = $verification->attempts + 1;

            $update = [
                'attempts' => $attempts,
                'updated_at' => now(),
            ];

            if ($attempts >= 5) {
                $update['locked_until'] = now()->addHours(24);
            }

            DB::table('email_verifications')
                ->where('user_id', $user->id)
                ->update($update);

            if ($attempts >= 5) {
                return 'Kode OTP salah. Batas 5 percobaan tercapai. Email dikunci selama 24 jam.';
            }

            return 'Kode OTP salah. Sisa percobaan: ' . (5 - $attempts);
        }

        User::whereKey($user->id)->update([
            'email_verified_at' => now(),
        ]);

        DB::table('email_verifications')
            ->where('user_id', $user->id)
            ->delete();

        return null;
    });

    if ($error !== null) {
        throw new RuntimeException($error);
    }
}

}