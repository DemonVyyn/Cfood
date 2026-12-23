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

        if ($verification) {
            $lastSent = $verification->last_sent_at
                ? Carbon::parse($verification->last_sent_at)
                : null;

            if ($lastSent && $lastSent->diffInSeconds($now) < 60) {
                throw new RuntimeException(
                    'Tunggu 60 detik sebelum meminta OTP kembali.'
                );
            }

            $windowStarted = $verification->resend_window_started_at
                ? Carbon::parse($verification->resend_window_started_at)
                : null;

            $resendCount = $verification->resend_count;

            if (
                !$windowStarted ||
                $windowStarted->diffInHours($now) >= 1
            ) {
                $resendCount = 0;
                $windowStarted = $now;
            }

            if ($resendCount >= 5) {
                throw new RuntimeException(
                    'Batas pengiriman OTP tercapai. Coba kembali satu jam lagi.'
                );
            }

            $resendCount++;
        } else {
            $resendCount = 1;
            $windowStarted = $now;
        }

        $code = (string) random_int(100000, 999999);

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

        DB::table('email_verifications')->updateOrInsert(
            ['user_id' => $user->id],
            [
                'code_hash' => Hash::make($code),
                'expires_at' => $now->copy()->addMinutes(5),
                'attempts' => 0,
                'last_sent_at' => $now,
                'resend_count' => $resendCount,
                'resend_window_started_at' => $windowStarted,
                'created_at' => $now,
                'updated_at' => $now,
            ]
        );
    }

    public function verify(User $user, string $code): void
    {
        $verification = DB::table('email_verifications')
            ->where('user_id', $user->id)
            ->first();

        if (!$verification) {
            throw new RuntimeException(
                'Kode OTP tidak ditemukan. Silakan minta kode baru.'
            );
        }

        if (Carbon::parse($verification->expires_at)->isPast()) {
            DB::table('email_verifications')
                ->where('user_id', $user->id)
                ->delete();

            throw new RuntimeException(
                'Kode OTP sudah kedaluwarsa. Silakan minta kode baru.'
            );
        }

        if ($verification->attempts >= 5) {
            DB::table('email_verifications')
                ->where('user_id', $user->id)
                ->delete();

            throw new RuntimeException(
                'Batas percobaan OTP tercapai. Silakan minta kode baru.'
            );
        }

        if (!Hash::check($code, $verification->code_hash)) {
            $attempts = $verification->attempts + 1;

            DB::table('email_verifications')
                ->where('user_id', $user->id)
                ->update([
                    'attempts' => $attempts,
                    'updated_at' => now(),
                ]);

            throw new RuntimeException(
                'Kode OTP salah. Sisa percobaan: ' . (5 - $attempts)
            );
        }

        DB::transaction(function () use ($user) {
            User::whereKey($user->id)->update([
                'email_verified_at' => now(),
            ]);

            DB::table('email_verifications')
                ->where('user_id', $user->id)
                ->delete();
        });
    }
}