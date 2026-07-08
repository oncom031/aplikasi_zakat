<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Carbon\Carbon;

class ZakatTransaction extends Model
{
    protected $fillable = [
        'transaction_code',
        'muzakki_id',
        'zakat_type_id',
        'rice_type_id',
        'payment_type',
        'number_of_people',
        'amount_rice',
        'amount_money',
        'infaq_amount',
        'payment_date',
        'notes',
        'recorded_by',
    ];

    protected function casts(): array
    {
        return [
            'payment_date' => 'date',
            'amount_rice' => 'decimal:2',
            'amount_money' => 'decimal:2',
            'infaq_amount' => 'decimal:2',
            'number_of_people' => 'integer',
        ];
    }

    /**
     * Get the muzakki that owns the transaction
     */
    public function muzakki(): BelongsTo
    {
        return $this->belongsTo(Muzakki::class);
    }

    /**
     * Get the zakat type
     */
    public function zakatType(): BelongsTo
    {
        return $this->belongsTo(ZakatType::class);
    }

    /**
     * Get the rice type
     */
    public function riceType(): BelongsTo
    {
        return $this->belongsTo(RiceType::class);
    }

    /**
     * Get the user who recorded this transaction
     */
    public function recordedBy(): BelongsTo
    {
        return $this->belongsTo(User::class, 'recorded_by');
    }

    /**
     * Generate unique transaction code
     */
    public static function generateTransactionCode(string $prefix = 'ZF'): string
    {
        $date = Carbon::now()->format('Ymd');
        $lastTransaction = static::where('transaction_code', 'like', "{$prefix}-{$date}-%")
            ->orderBy('transaction_code', 'desc')
            ->first();

        if ($lastTransaction) {
            $lastNumber = (int) substr($lastTransaction->transaction_code, -4);
            $newNumber = $lastNumber + 1;
        } else {
            $newNumber = 1;
        }

        return sprintf('%s-%s-%04d', $prefix, $date, $newNumber);
    }

    /**
     * Scope for searching transactions
     */
    public function scopeSearch($query, ?string $search)
    {
        if (!$search) {
            return $query;
        }

        return $query->where(function ($q) use ($search) {
            $q->where('transaction_code', 'like', "%{$search}%")
              ->orWhereHas('muzakki', function ($mq) use ($search) {
                  $mq->where('name', 'like', "%{$search}%");
              });
        });
    }

    /**
     * Scope for filtering by payment type
     */
    public function scopePaymentType($query, ?string $type)
    {
        if (!$type || $type === 'all') {
            return $query;
        }

        return $query->where('payment_type', $type);
    }

    /**
     * Scope for filtering by date range
     */
    public function scopeDateRange($query, ?string $from, ?string $to)
    {
        if ($from) {
            $query->whereDate('payment_date', '>=', $from);
        }

        if ($to) {
            $query->whereDate('payment_date', '<=', $to);
        }

        return $query;
    }

    /**
     * Scope for filtering by zakat type
     */
    public function scopeZakatType($query, ?int $typeId)
    {
        if (!$typeId) {
            return $query;
        }

        return $query->where('zakat_type_id', $typeId);
    }

    /**
     * Get formatted amount based on payment type
     */
    public function getFormattedAmountAttribute(): string
    {
        if ($this->payment_type === 'beras') {
            return number_format($this->amount_rice, 2) . ' kg';
        }

        return 'Rp ' . number_format($this->amount_money, 0, ',', '.');
    }

    /**
     * Get equivalent value (if beras show money, if money show rice)
     */
    public function getEquivalentAmountAttribute(): string
    {
        $ricePrice = (float) ZakatSetting::getValue('rice_price_per_kg', 28000);

        if ($this->payment_type === 'beras') {
            $equivalent = $this->amount_rice * $ricePrice;
            return '~ Rp ' . number_format($equivalent, 0, ',', '.');
        }

        $equivalent = $this->amount_money / $ricePrice;
        return '~ ' . number_format($equivalent, 2) . ' kg';
    }
}
