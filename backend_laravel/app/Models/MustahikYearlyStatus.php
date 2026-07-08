<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class MustahikYearlyStatus extends Model
{
    protected $table = 'mustahik_yearly_statuses';

    protected $fillable = [
        'mustahik_id',
        'year',
        'asnaf_category',
        'status',
        'notes',
        'custom_percentage',
        'custom_amount_money',
        'custom_amount_rice',
    ];

    protected function casts(): array
    {
        return [
            'mustahik_id' => 'integer',
            'year' => 'integer',
            'custom_percentage' => 'decimal:2',
            'custom_amount_money' => 'decimal:2',
            'custom_amount_rice' => 'decimal:2',
        ];
    }

    /**
     * Get the mustahik profile
     */
    public function mustahik(): BelongsTo
    {
        return $this->belongsTo(Mustahik::class);
    }
}
