<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ZakatDistributionSetting extends Model
{
    protected $fillable = [
        'year',
        'asnaf_category',
        'percentage_money',
        'percentage_rice',
    ];

    protected function casts(): array
    {
        return [
            'year' => 'integer',
            'percentage_money' => 'decimal:2',
            'percentage_rice' => 'decimal:2',
        ];
    }
}
