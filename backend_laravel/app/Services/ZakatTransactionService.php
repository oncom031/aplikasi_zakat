<?php

namespace App\Services;

use App\Models\ZakatTransaction;
use App\Models\Muzakki;
use App\Models\ZakatSetting;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\DB;

class ZakatTransactionService
{
    /**
     * Get paginated transactions with filters
     */
    public function getTransactions(array $filters = [], int $perPage = 20): LengthAwarePaginator
    {
        $query = ZakatTransaction::with(['muzakki', 'zakatType', 'riceType', 'recordedBy'])
            ->orderBy('payment_date', 'desc')
            ->orderBy('created_at', 'desc');

        // Apply filters
        if (!empty($filters['search'])) {
            $query->search($filters['search']);
        }

        if (!empty($filters['payment_type'])) {
            $query->paymentType($filters['payment_type']);
        }

        if (!empty($filters['from']) || !empty($filters['to'])) {
            $query->dateRange($filters['from'] ?? null, $filters['to'] ?? null);
        }

        if (!empty($filters['zakat_type_id'])) {
            $query->zakatType($filters['zakat_type_id']);
        }

        return $query->paginate($perPage);
    }

    /**
     * Get transaction by ID
     */
    public function getTransactionById(int $id): ?ZakatTransaction
    {
        return ZakatTransaction::with(['muzakki', 'zakatType', 'riceType', 'recordedBy'])->find($id);
    }

    /**
     * Create new transaction
     */
    public function createTransaction(array $data, int $userId): ZakatTransaction
    {
        return DB::transaction(function () use ($data, $userId) {
            // Create or get muzakki
            $muzakki = $this->createOrGetMuzakki([
                'name' => $data['muzakki_name'],
                'nik' => $data['muzakki_nik'] ?? null,
                'phone' => $data['muzakki_phone'] ?? '-',
                'address' => $data['muzakki_address'] ?? '-',
            ]);

            // Calculate amounts based on payment type
            $amountRice = 0;
            $amountMoney = 0;
            $infaqAmount = $data['infaq_amount'] ?? 0;

            if ($data['payment_type'] === 'beras') {
                $amountRice = $data['amount_rice'];
                // Calculate equivalent money for reference (using selected rice type or default)
                if (isset($data['rice_type_id'])) {
                    $riceType = \App\Models\RiceType::find($data['rice_type_id']);
                } else {
                    $riceType = \App\Models\RiceType::active()->orderBy('sort_order')->first();
                }
                $ricePrice = $riceType ? $riceType->price_per_kg : 12000;
                $amountMoney = $amountRice * $ricePrice;
            } else {
                // Payment type = uang
                // Get selected rice type price or use default
                if (isset($data['rice_type_id'])) {
                    $riceType = \App\Models\RiceType::find($data['rice_type_id']);
                } else {
                    $riceType = \App\Models\RiceType::active()->orderBy('sort_order')->first();
                }
                $ricePrice = $riceType ? $riceType->price_per_kg : 12000;
                
                // amount_money from form already includes infaq
                $amountMoney = $data['amount_money'];
                
                // Calculate equivalent rice for reference
                $amountRice = ($amountMoney - $infaqAmount) / $ricePrice;
            }

            // Generate transaction code
            $transactionCode = ZakatTransaction::generateTransactionCode('ZF');

            // Create transaction
            $transaction = ZakatTransaction::create([
                'transaction_code' => $transactionCode,
                'muzakki_id' => $muzakki->id,
                'zakat_type_id' => $data['zakat_type_id'],
                'rice_type_id' => $data['rice_type_id'] ?? null,
                'payment_type' => $data['payment_type'],
                'number_of_people' => $data['number_of_people'],
                'amount_rice' => $amountRice,
                'amount_money' => $amountMoney,
                'infaq_amount' => $infaqAmount,
                'payment_date' => $data['payment_date'],
                'notes' => $data['notes'] ?? null,
                'recorded_by' => $userId,
            ]);

            return $transaction->load(['muzakki', 'zakatType', 'riceType', 'recordedBy']);
        });
    }

    /**
     * Update transaction
     */
    public function updateTransaction(int $id, array $data): ?ZakatTransaction
    {
        $transaction = $this->getTransactionById($id);
        
        if (!$transaction) {
            return null;
        }

        return DB::transaction(function () use ($transaction, $data) {
            // Update muzakki if provided
            if (isset($data['muzakki_name'])) {
                $transaction->muzakki->update([
                    'name' => $data['muzakki_name'],
                    'nik' => $data['muzakki_nik'] ?? $transaction->muzakki->nik,
                    'phone' => $data['muzakki_phone'] ?? $transaction->muzakki->phone,
                    'address' => $data['muzakki_address'] ?? $transaction->muzakki->address,
                ]);
            }

            // Recalculate amounts if payment type changed
            $updateData = [];
            
            if (isset($data['payment_type'])) {
                $updateData['payment_type'] = $data['payment_type'];
                
                if ($data['payment_type'] === 'beras' && isset($data['amount_rice'])) {
                    $updateData['amount_rice'] = $data['amount_rice'];
                    // Use first active rice type for reference
                    $riceType = \App\Models\RiceType::active()->orderBy('sort_order')->first();
                    $ricePrice = $riceType ? $riceType->price_per_kg : 12000;
                    $updateData['amount_money'] = $data['amount_rice'] * $ricePrice;
                } elseif ($data['payment_type'] === 'uang' && isset($data['amount_money'])) {
                    $updateData['amount_money'] = $data['amount_money'];
                    // Use first active rice type for reference
                    $riceType = \App\Models\RiceType::active()->orderBy('sort_order')->first();
                    $ricePrice = $riceType ? $riceType->price_per_kg : 12000;
                    $updateData['amount_rice'] = $data['amount_money'] / $ricePrice;
                }
            }

            // Update other fields
            if (isset($data['number_of_people'])) {
                $updateData['number_of_people'] = $data['number_of_people'];
            }
            if (isset($data['payment_date'])) {
                $updateData['payment_date'] = $data['payment_date'];
            }
            if (isset($data['notes'])) {
                $updateData['notes'] = $data['notes'];
            }

            $transaction->update($updateData);

            return $transaction->fresh(['muzakki', 'zakatType', 'recordedBy']);
        });
    }

    /**
     * Delete transaction
     */
    public function deleteTransaction(int $id): bool
    {
        $transaction = $this->getTransactionById($id);
        
        if (!$transaction) {
            return false;
        }

        return $transaction->delete();
    }

    /**
     * Create or get muzakki by phone
     */
    private function createOrGetMuzakki(array $data): Muzakki
    {
        // Try to find existing muzakki by phone (if it is a valid phone, not default '-')
        $muzakki = null;
        if (!empty($data['phone']) && $data['phone'] !== '-') {
            $muzakki = Muzakki::where('phone', $data['phone'])->first();
        }

        if ($muzakki) {
            // Update if data changed
            $muzakki->update([
                'name' => $data['name'],
                'nik' => $data['nik'],
                'address' => $data['address'],
            ]);
            return $muzakki;
        }

        // Create new muzakki
        return Muzakki::create($data);
    }

    /**
     * Calculate suggested amount based on number of people and rice type
     */
    public function calculateSuggestedAmount(int $numberOfPeople, string $paymentType, ?int $riceTypeId = null): array
    {
        $ricePerPerson = (float) ZakatSetting::getValue('fitrah_rice_per_person', 2.5);
        
        // Get rice price from selected type or default to first active rice type
        if ($riceTypeId) {
            $riceType = \App\Models\RiceType::find($riceTypeId);
        } else {
            // Get first active rice type as default
            $riceType = \App\Models\RiceType::active()->orderBy('sort_order')->first();
        }
        
        // If still no rice type found, use a reasonable default price
        $ricePrice = $riceType ? $riceType->price_per_kg : 12000;
        $riceTypeName = $riceType ? $riceType->name : 'Default';

        $totalRice = $numberOfPeople * $ricePerPerson;
        $totalMoney = $totalRice * $ricePrice;

        return [
            'number_of_people' => $numberOfPeople,
            'suggested_rice' => $totalRice,
            'suggested_money' => $totalMoney,
            'rice_per_person' => $ricePerPerson,
            'price_per_kg' => $ricePrice,
            'rice_type_name' => $riceTypeName,
        ];
    }
}
