<?php

namespace Database\Seeders;

use App\Models\User;
use App\Models\Mitra;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class UserSeeder extends Seeder
{
    public function run(): void
    {
        // CUSTOMER
        User::updateOrCreate(
            [
                'email' => 'customer@gmail.com',
                'phone' => '081111111111',
            ],
            [
                'nama' => 'Customer Cfood',
                'password' => Hash::make('customer123'),
                'role' => 'customer',
                'status' => 'active',
            ]
        );

        $mitra = User::updateOrCreate(
            [
                'email' => 'mitra@gmail.com',
                'phone' => '082222222222',
            ],
            [
                'nama' => 'Mitra CFood',
                'password' => Hash::make('mitra123'),
                'role' => 'mitra',
                'status' => 'active',
            ]
        );

        User::updateOrCreate(
            [
                'email' => 'admin@gmail.com',
                'phone' => '083333333333',
            ],
            [
                'nama' => 'Admin',
                'password' => Hash::make('admin123'),
                'role' => 'admin',
                'status' => 'active',
            ]
        );
    }
}
