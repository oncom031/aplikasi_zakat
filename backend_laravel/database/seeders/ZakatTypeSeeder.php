<?php

namespace Database\Seeders;

use App\Models\ZakatType;
use Illuminate\Database\Seeder;

class ZakatTypeSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $types = [
            [
                'name' => 'Zakat Fitrah',
                'slug' => 'fitrah',
                'description' => 'Zakat yang wajib dikeluarkan oleh setiap muslim pada bulan Ramadan',
                'is_active' => true,
            ],
            [
                'name' => 'Zakat Mal',
                'slug' => 'mal',
                'description' => 'Zakat harta yang mencapai nisab dan haul',
                'is_active' => true,
            ],
            [
                'name' => 'Zakat Penghasilan',
                'slug' => 'penghasilan',
                'description' => 'Zakat yang dikeluarkan dari penghasilan profesi',
                'is_active' => false, // Not yet implemented
            ],
        ];

        foreach ($types as $type) {
            ZakatType::create($type);
        }
    }
}
