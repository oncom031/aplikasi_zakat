<?php

namespace Database\Seeders;

use App\Models\Mustahik;
use App\Models\MustahikYearlyStatus;
use Illuminate\Database\Seeder;

class MustahikSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $mustahiks = [
            [
                'name' => 'Slamet Rahardjo',
                'nik' => '3201234567890010',
                'phone' => '082111222333',
                'address' => 'Kampung Melayu RT 05 RW 02, Jakarta Timur',
                'yearly_statuses' => [
                    [
                        'year' => 2025,
                        'asnaf_category' => 'fakir',
                        'status' => 'sudah_menerima',
                        'notes' => 'Sangat membutuhkan bantuan pangan mendesak.',
                    ],
                    [
                        'year' => 2026,
                        'asnaf_category' => 'fakir',
                        'status' => 'layak',
                        'notes' => 'Kondisi kesehatan menurun, lansia tinggal sendiri.',
                        'custom_amount_money' => 250000.00,
                        'custom_amount_rice' => 5.00,
                    ]
                ]
            ],
            [
                'name' => 'Kartini',
                'nik' => '3201234567890011',
                'phone' => '082111222334',
                'address' => 'Kampung Baru RT 01 RW 04, Jakarta Barat',
                'yearly_statuses' => [
                    [
                        'year' => 2025,
                        'asnaf_category' => 'miskin',
                        'status' => 'sudah_menerima',
                        'notes' => 'Ibu rumah tangga dengan 4 anak sekolah.',
                    ],
                    [
                        'year' => 2026,
                        'asnaf_category' => 'miskin',
                        'status' => 'layak',
                        'notes' => 'Suami serabutan, membutuhkan bantuan SPP anak.',
                    ]
                ]
            ],
            [
                'name' => 'Joko Widodo (Amil)',
                'nik' => '3201234567890012',
                'phone' => '082111222335',
                'address' => 'Pisangan Lama RT 10 RW 03, Jakarta Timur',
                'yearly_statuses' => [
                    [
                        'year' => 2026,
                        'asnaf_category' => 'amil',
                        'status' => 'layak',
                        'notes' => 'Petugas pengumpul zakat masjid setempat.',
                    ]
                ]
            ],
            [
                'name' => 'Dewi Sartika',
                'nik' => '3201234567890013',
                'phone' => '082111222336',
                'address' => 'Pondok Indah RT 02 RW 01, Jakarta Selatan',
                'yearly_statuses' => [
                    [
                        'year' => 2025,
                        'asnaf_category' => 'muallaf',
                        'status' => 'sudah_menerima',
                        'notes' => 'Baru masuk Islam 6 bulan yang lalu.',
                    ]
                ]
            ],
            [
                'name' => 'Bambang Pamungkas',
                'nik' => '3201234567890014',
                'phone' => '082111222337',
                'address' => 'Kebayoran Lama RT 04 RW 05, Jakarta Selatan',
                'yearly_statuses' => [
                    [
                        'year' => 2026,
                        'asnaf_category' => 'gharim',
                        'status' => 'layak',
                        'notes' => 'Terlilit hutang biaya pengobatan rumah sakit.',
                    ]
                ]
            ]
        ];

        foreach ($mustahiks as $item) {
            $statuses = $item['yearly_statuses'];
            unset($item['yearly_statuses']);

            $mustahik = Mustahik::create($item);

            foreach ($statuses as $status) {
                $status['mustahik_id'] = $mustahik->id;
                MustahikYearlyStatus::create($status);
            }
        }
    }
}
