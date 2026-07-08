<?php

namespace Database\Seeders;

use App\Models\ZakatTransaction;
use App\Models\ZakatType;
use App\Models\Muzakki;
use App\Models\User;
use Illuminate\Database\Seeder;
use Carbon\Carbon;

class ZakatTransactionSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $fitrahType = ZakatType::where('slug', 'fitrah')->first();
        $muzakkis = Muzakki::all();
        $admin = User::where('email', 'admin@zakat.com')->first();

        if (!$fitrahType || $muzakkis->isEmpty() || !$admin) {
            $this->command->warn('Please run ZakatTypeSeeder, MuzakkiSeeder, and UserSeeder first!');
            return;
        }

        // Sample transactions for the current month
        $transactions = [
            [
                'muzakki_id' => $muzakkis[0]->id,
                'zakat_type_id' => $fitrahType->id,
                'payment_type' => 'beras',
                'number_of_people' => 5,
                'amount_rice' => 12.5,
                'amount_money' => 0,
                'payment_date' => Carbon::now()->subDays(5),
                'notes' => 'Dibayar penuh untuk 1 keluarga',
                'recorded_by' => $admin->id,
            ],
            [
                'muzakki_id' => $muzakkis[1]->id,
                'zakat_type_id' => $fitrahType->id,
                'payment_type' => 'uang',
                'number_of_people' => 4,
                'amount_rice' => 0,
                'amount_money' => 280000,
                'payment_date' => Carbon::now()->subDays(4),
                'notes' => null,
                'recorded_by' => $admin->id,
            ],
            [
                'muzakki_id' => $muzakkis[2]->id,
                'zakat_type_id' => $fitrahType->id,
                'payment_type' => 'beras',
                'number_of_people' => 3,
                'amount_rice' => 7.5,
                'amount_money' => 0,
                'payment_date' => Carbon::now()->subDays(3),
                'notes' => 'Beras kualitas premium',
                'recorded_by' => $admin->id,
            ],
            [
                'muzakki_id' => $muzakkis[3]->id,
                'zakat_type_id' => $fitrahType->id,
                'payment_type' => 'uang',
                'number_of_people' => 6,
                'amount_rice' => 0,
                'amount_money' => 420000,
                'payment_date' => Carbon::now()->subDays(2),
                'notes' => 'Termasuk untuk pembantu',
                'recorded_by' => $admin->id,
            ],
            [
                'muzakki_id' => $muzakkis[4]->id,
                'zakat_type_id' => $fitrahType->id,
                'payment_type' => 'beras',
                'number_of_people' => 2,
                'amount_rice' => 5.0,
                'amount_money' => 0,
                'payment_date' => Carbon::now()->subDays(1),
                'notes' => null,
                'recorded_by' => $admin->id,
            ],
        ];

        foreach ($transactions as $transaction) {
            $transaction['transaction_code'] = ZakatTransaction::generateTransactionCode('ZF');
            ZakatTransaction::create($transaction);
        }

        $this->command->info('Created ' . count($transactions) . ' sample transactions');
    }
}
