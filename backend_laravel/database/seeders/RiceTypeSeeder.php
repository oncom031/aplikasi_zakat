<?php

namespace Database\Seeders;

use App\Models\RiceType;
use Illuminate\Database\Seeder;

class RiceTypeSeeder extends Seeder
{
    public function run(): void
    {
        $riceTypes = [
            [
                'name' => 'Beras Premium (IR64)',
                'price_per_kg' => 15000,
                'is_active' => true,
                'sort_order' => 1,
            ],
            [
                'name' => 'Beras Medium',
                'price_per_kg' => 12000,
                'is_active' => true,
                'sort_order' => 2,
            ],
            [
                'name' => 'Beras Ekonomis',
                'price_per_kg' => 10000,
                'is_active' => true,
                'sort_order' => 3,
            ],
        ];

        foreach ($riceTypes as $riceType) {
            RiceType::create($riceType);
        }
    }
}
