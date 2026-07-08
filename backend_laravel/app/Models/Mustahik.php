<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

class Mustahik extends Model
{
    protected $fillable = [
        'name',
        'nik',
        'phone',
        'address',
    ];

    /**
     * Get all yearly statuses for the mustahik
     */
    public function yearlyStatuses(): HasMany
    {
        return $this->hasMany(MustahikYearlyStatus::class);
    }

    /**
     * Get the status for a specific year (default to current year)
     */
    public function currentYearStatus(): HasOne
    {
        return $this->hasOne(MustahikYearlyStatus::class)->where('year', now()->year);
    }

    /**
     * Search mustahik by name, NIK, or phone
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

    /**
     * Filter mustahik that are active/registered in a specific year
     */
    public function scopeForYear($query, ?int $year)
    {
        if (!$year) {
            return $query;
        }

        return $query->whereHas('yearlyStatuses', function ($q) use ($year) {
            $q->where('year', $year);
        });
    }
}
