<?php

namespace Database\Seeders;

use App\Models\User;
use App\Models\Mitra;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class UserSeeder extends Seeder
{
    public function run(): void
    {
        // CUSTOMER
        User::updateOrCreate(
            ['email' => 'customer@gmail.com'],
            [
                'nama' => 'Customer Cfood',
                'phone' => '081111111111',
                'password' => Hash::make('customer123'),
                'role' => 'customer',
                'status' => 'active',
            ]
        );

        // MITRA
        $mitra = User::updateOrCreate(
            ['email' => 'mitra@gmail.com'],
            [
                'nama' => 'Mitra CFood',
                'phone' => '082222222222',
                'password' => Hash::make('mitra123'),
                'role' => 'mitra',
                'status' => 'active',
            ]
        );

        // WAJIB: role='mitra' saja tidak cukup.
        // User::mitra() adalah hasOne ke tabel mitra via user_id.
        Mitra::updateOrCreate(
            ['user_id' => $mitra->id],
            [
                'nama_toko' => 'Mitra CFood',
                'deskripsi_toko' =>
                    'Mitra penjual makanan surplus untuk mengurangi food waste.',
                'alamat' => 'Batam Center',
                'latitude' => 1.1300000,
                'longitude' => 104.0500000,
                'nomor_telepon' => '082222222222',
                'status_verifikasi' => 'verified',
            ]
        );

        // ADMIN
        User::updateOrCreate(
            ['email' => 'admin@gmail.com'],
            [
                'nama' => 'Admin',
                'phone' => '083333333333',
                'password' => Hash::make('admin123'),
                'role' => 'admin',
                'status' => 'active',
            ]
        );

        // Akun seeder = data dummy, tandai sudah terverifikasi.
        // Query Builder sengaja dipakai karena 'email_verified_at'
        // tidak ada di User::$fillable (fill() akan membuangnya).
        DB::table('users')
            ->whereIn('email', [
                'customer@gmail.com',
                'mitra@gmail.com',
                'admin@gmail.com',
            ])
            ->update(['email_verified_at' => now()]);
    }
}