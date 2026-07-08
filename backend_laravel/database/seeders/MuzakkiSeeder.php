<?php

namespace Database\Seeders;

use App\Models\Muzakki;
use Illuminate\Database\Seeder;

class MuzakkiSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $muzakkis = [
            [
                'name' => 'Ahmad Hidayat',
                'nik' => '3201234567890001',
                'phone' => '081234567890',
                'address' => 'Jl. Merdeka No. 123, Jakarta Pusat',
            ],
            [
                'name' => 'Siti Nurhaliza',
                'nik' => '3201234567890002',
                'phone' => '081234567891',
                'address' => 'Jl. Sudirman No. 456, Jakarta Selatan',
            ],
            [
                'name' => 'Budi Santoso',
                'nik' => null,
                'phone' => '081234567892',
                'address' => 'Jl. Gatot Subroto No. 789, Jakarta Barat',
            ],
            [
                'name' => 'Fatimah Azzahra',
                'nik' => '3201234567890004',
                'phone' => '081234567893',
                'address' => 'Jl. Ahmad Yani No. 321, Jakarta Timur',
            ],
            [
                'name' => 'Muhammad Rizki',
                'nik' => null,
                'phone' => '081234567894',
                'address' => 'Jl. Thamrin No. 654, Jakarta Pusat',
            ],
        ];

        foreach ($muzakkis as $muzakki) {
            Muzakki::create($muzakki);
        }
    }
}
