<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class UserSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        // Create admin user
        User::create([
            'name' => 'Administrator',
            'email' => 'admin@zakat.com',
            'password' => Hash::make('password123'),
            'phone' => '081234567890',
            'role' => 'admin',
            'is_active' => true,
            'email_verified_at' => now(),
        ]);

        // Create regular user for testing
        User::create([
            'name' => 'User Test',
            'email' => 'user@zakat.com',
            'password' => Hash::make('password123'),
            'phone' => '081234567891',
            'role' => 'user',
            'is_active' => true,
            'email_verified_at' => now(),
        ]);

        // Create inactive user for testing
        User::create([
            'name' => 'User Nonaktif',
            'email' => 'inactive@zakat.com',
            'password' => Hash::make('password123'),
            'phone' => '081234567892',
            'role' => 'user',
            'is_active' => false,
            'email_verified_at' => now(),
        ]);
    }
}
