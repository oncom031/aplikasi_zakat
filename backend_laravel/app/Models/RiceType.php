<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class RiceType extends Model
{
    protected $fillable = [
        'name',
        'price_per_kg',
        'is_active',
        'sort_order',
    ];

    protected $casts = [
        'price_per_kg' => 'decimal:2',
        'is_active' => 'boolean',
        'sort_order' => 'integer',
    ];

    /**
     * Scope active rice types
     */
    public function scopeActive($query)
    {
        return $query->where('is_active', true);
    }

    /**
     * Scope ordered rice types
     */
    public function scopeOrdered($query)
    {
        return $query->orderBy('sort_order')->orderBy('name');
    }

    /**
     * Get formatted price
     */
    public function getFormattedPriceAttribute(): string
    {
        return 'Rp ' . number_format($this->price_per_kg, 0, ',', '.');
    }

    /**
     * Relationship: Transactions using this rice type
     */
    public function transactions()
    {
        return $this->hasMany(\App\Models\ZakatTransaction::class, 'rice_type_id');
    }
}
