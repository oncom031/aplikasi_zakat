<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class ZakatDistribution extends Model
{
    protected $fillable = [
        'mustahik_id',
        'year',
        'amount_money',
        'amount_rice',
        'notes',
        'recorded_by',
        'distributed_at',
    ];

    protected function casts(): array
    {
        return [
            'mustahik_id' => 'integer',
            'year' => 'integer',
            'amount_money' => 'decimal:2',
            'amount_rice' => 'decimal:2',
            'recorded_by' => 'integer',
            'distributed_at' => 'date',
        ];
    }

    /**
     * Get the mustahik who received the distribution
     */
    public function mustahik(): BelongsTo
    {
        return $this->belongsTo(Mustahik::class);
    }

    /**
     * Get the user who recorded this distribution
     */
    public function recordedBy(): BelongsTo
    {
        return $this->belongsTo(User::class, 'recorded_by');
    }
}
