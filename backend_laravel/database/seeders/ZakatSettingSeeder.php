<?php

namespace Database\Seeders;

use App\Models\ZakatSetting;
use Illuminate\Database\Seeder;

class ZakatSettingSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $settings = [
            [
                'key' => 'rice_price_per_kg',
                'value' => '28000',
                'description' => 'Harga beras per kilogram dalam Rupiah (untuk konversi zakat fitrah)',
            ],
            [
                'key' => 'fitrah_rice_per_person',
                'value' => '2.5',
                'description' => 'Jumlah beras zakat fitrah per jiwa dalam kilogram',
            ],
        ];

        foreach ($settings as $setting) {
            ZakatSetting::create($setting);
        }
    }
}
