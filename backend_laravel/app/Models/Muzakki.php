<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Muzakki extends Model
{
    protected $fillable = [
        'name',
        'nik',
        'phone',
        'address',
    ];

    /**
     * Get all transactions for this muzakki
     */
    public function transactions(): HasMany
    {
        return $this->hasMany(ZakatTransaction::class);
    }

    /**
     * Get total zakat paid by this muzakki
     */
    public function getTotalZakatAttribute(): array
    {
        return [
            'total_transactions' => $this->transactions()->count(),
            'total_money' => $this->transactions()->sum('amount_money'),
            'total_rice' => $this->transactions()->sum('amount_rice'),
        ];
    }

    /**
     * Search muzakki by name or phone
     */
    public function scopeSearch($query, ?string $search)
    {
        if (!$search) {
            return $query;
        }

        return $query->where(function ($q) use ($search) {
            $q->where('name', 'like', "%{$search}%")
              ->orWhere('phone', 'like', "%{$search}%")
              ->orWhere('nik', 'like', "%{$search}%");
        });
    }
}
