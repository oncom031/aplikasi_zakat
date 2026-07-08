<?php

namespace App\Services;

use App\Models\Mustahik;
use App\Models\MustahikYearlyStatus;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\DB;

class MustahikService
{
    /**
     * Get paginated mustahiks with yearly status filter
     */
    public function getMustahiks(array $filters = [], int $perPage = 20): LengthAwarePaginator
    {
        $year = $filters['year'] ?? now()->year;

        // Query mustahiks and eager load the yearly status for the specified year
        $query = Mustahik::with(['yearlyStatuses' => function ($q) use ($year) {
            $q->where('year', $year);
        }]);

        // Search profile
        if (!empty($filters['search'])) {
            $query->search($filters['search']);
        }

        // Filter by year presence: if user wants ONLY those who have yearly status in that year
        if (!empty($filters['year_only'])) {
            $query->forYear($year);
        }

        // Filter by Asnaf category (requires joining or whereHas)
        if (!empty($filters['asnaf_category'])) {
            $query->whereHas('yearlyStatuses', function ($q) use ($year, $filters) {
                $q->where('year', $year)
                  ->where('asnaf_category', $filters['asnaf_category']);
            });
        }

        // Filter by status (layak, tidak_layak, sudah_menerima)
        if (!empty($filters['status'])) {
            $query->whereHas('yearlyStatuses', function ($q) use ($year, $filters) {
                $q->where('year', $year)
                  ->where('status', $filters['status']);
            });
        }

        return $query->paginate($perPage);
    }

    /**
     * Get a mustahik by ID with yearly statuses
     */
    public function getMustahikById(int $id): ?Mustahik
    {
        return Mustahik::with('yearlyStatuses')->find($id);
    }

    /**
     * Create or update Mustahik with yearly status
     */
    public function createOrUpdateMustahik(array $data): Mustahik
    {
        return DB::transaction(function () use ($data) {
            $mustahik = null;

            // 1. Try to find existing mustahik by NIK (if provided)
            if (!empty($data['nik'])) {
                $mustahik = Mustahik::where('nik', $data['nik'])->first();
            }

            // 2. Try to find by phone (if provided and not found by NIK)
            if (!$mustahik && !empty($data['phone'])) {
                $mustahik = Mustahik::where('phone', $data['phone'])->first();
            }

            // 3. Update or create mustahik profile
            if ($mustahik) {
                $mustahik->update([
                    'name' => $data['name'],
                    'nik' => $data['nik'] ?? $mustahik->nik,
                    'phone' => $data['phone'] ?? $mustahik->phone,
                    'address' => $data['address'] ?? $mustahik->address,
                ]);
            } else {
                $mustahik = Mustahik::create([
                    'name' => $data['name'],
                    'nik' => $data['nik'] ?? null,
                    'phone' => $data['phone'] ?? null,
                    'address' => $data['address'] ?? null,
                ]);
            }

            // 4. Create or update yearly status
            $year = $data['year'] ?? now()->year;
            MustahikYearlyStatus::updateOrCreate(
                [
                    'mustahik_id' => $mustahik->id,
                    'year' => $year,
                ],
                [
                    'asnaf_category' => $data['asnaf_category'],
                    'status' => $data['status'] ?? 'layak',
                    'notes' => $data['notes'] ?? null,
                ]
            );

            return $mustahik->load(['yearlyStatuses' => function ($q) use ($year) {
                $q->where('year', $year);
            }]);
        });
    }

    /**
     * Update only the profile of a Mustahik
     */
    public function updateProfile(int $id, array $data): ?Mustahik
    {
        $mustahik = Mustahik::find($id);
        if (!$mustahik) {
            return null;
        }

        $mustahik->update($data);
        return $mustahik;
    }

    /**
     * Delete a Mustahik (will cascade delete yearly statuses)
     */
    public function deleteMustahik(int $id): bool
    {
        $mustahik = Mustahik::find($id);
        if (!$mustahik) {
            return false;
        }

        return $mustahik->delete();
    }

    /**
     * Delete only a yearly status record
     */
    public function deleteYearlyStatus(int $mustahikId, int $year): bool
    {
        $status = MustahikYearlyStatus::where('mustahik_id', $mustahikId)
            ->where('year', $year)
            ->first();

        if (!$status) {
            return false;
        }

        return $status->delete();
    }
}
