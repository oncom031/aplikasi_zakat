<?php

namespace App\Services;

use App\Models\Mustahik;
use App\Models\MustahikYearlyStatus;
use App\Models\ZakatDistribution;
use App\Models\ZakatDistributionSetting;
use App\Models\ZakatTransaction;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;

class ZakatDistributionService
{
    /**
     * Get summary of zakat collections and distribution for a specific year
     */
    public function getYearSummary(int $year): array
    {
        $startDate = Carbon::create($year, 1, 1)->startOfDay();
        $endDate = Carbon::create($year, 12, 31)->endOfDay();

        // 1. Zakat Collected
        $transactions = ZakatTransaction::whereBetween('payment_date', [$startDate, $endDate])->get();
        $totalCollectedMoney = (float) $transactions->sum('amount_money');
        $totalCollectedRice = (float) $transactions->sum('amount_rice');

        // 2. Zakat Distributed
        $distributions = ZakatDistribution::where('year', $year)->get();
        $totalDistributedMoney = (float) $distributions->sum('amount_money');
        $totalDistributedRice = (float) $distributions->sum('amount_rice');

        // 3. Mustahik Counts
        $mustahikCount = MustahikYearlyStatus::where('year', $year)
            ->where('status', '!=', 'tidak_layak')
            ->count();

        $distributedCount = ZakatDistribution::where('year', $year)->count();

        return [
            'year' => $year,
            'collected' => [
                'total_money' => $totalCollectedMoney,
                'total_rice' => $totalCollectedRice,
            ],
            'distributed' => [
                'total_money' => $totalDistributedMoney,
                'total_rice' => $totalDistributedRice,
                'count' => $distributedCount,
            ],
            'remaining' => [
                'total_money' => max(0.00, $totalCollectedMoney - $totalDistributedMoney),
                'total_rice' => max(0.00, $totalCollectedRice - $totalDistributedRice),
            ],
            'total_eligible_mustahik' => $mustahikCount,
        ];
    }

    /**
     * Get settings for a year (asnaf percentages)
     */
    public function getDistributionSettings(int $year): array
    {
        $settings = ZakatDistributionSetting::where('year', $year)->get();
        
        $categories = ['fakir', 'miskin', 'amil', 'muallaf', 'riqab', 'gharim', 'fisabilillah', 'ibnu_sabil'];
        $money = [];
        $rice = [];

        foreach ($categories as $cat) {
            $setting = $settings->firstWhere('asnaf_category', $cat);
            $money[$cat] = $setting ? (float) $setting->percentage_money : 0.00;
            $rice[$cat] = $setting ? (float) $setting->percentage_rice : 0.00;
        }

        return [
            'money' => $money,
            'rice' => $rice,
        ];
    }

    /**
     * Save settings for a year
     */
    public function saveDistributionSettings(int $year, array $percentagesMoney, array $percentagesRice): array
    {
        return DB::transaction(function () use ($year, $percentagesMoney, $percentagesRice) {
            $totalMoney = 0;
            $totalRice = 0;
            
            $categories = ['fakir', 'miskin', 'amil', 'muallaf', 'riqab', 'gharim', 'fisabilillah', 'ibnu_sabil'];

            foreach ($categories as $category) {
                $pMoney = $percentagesMoney[$category] ?? 0.00;
                $pRice = $percentagesRice[$category] ?? 0.00;
                
                $totalMoney += $pMoney;
                $totalRice += $pRice;

                ZakatDistributionSetting::updateOrCreate(
                    [
                        'year' => $year,
                        'asnaf_category' => $category,
                    ],
                    [
                        'percentage_money' => $pMoney,
                        'percentage_rice' => $pRice,
                    ]
                );
            }

            if ($totalMoney > 100.01) {
                throw new \Exception('Total persentase alokasi uang tidak boleh melebihi 100%');
            }
            if ($totalRice > 100.01) {
                throw new \Exception('Total persentase alokasi beras tidak boleh melebihi 100%');
            }

            return $this->getDistributionSettings($year);
        });
    }

    /**
     * Calculate and simulate the distribution for all active mustahiks for a year
     */
    public function calculateDistributionSimulation(int $year): array
    {
        // 1. Get totals
        $summary = $this->getYearSummary($year);
        $totalMoney = $summary['collected']['total_money'];
        $totalRice = $summary['collected']['total_rice'];

        // 2. Get settings
        $settings = $this->getDistributionSettings($year);
        $moneySettings = $settings['money'];
        $riceSettings = $settings['rice'];

        // 3. Get mustahiks active in this year (and not ineligible)
        $mustahikStatuses = MustahikYearlyStatus::with('mustahik')
            ->where('year', $year)
            ->where('status', '!=', 'tidak_layak')
            ->get();

        // Group mustahiks by asnaf category
        $grouped = $mustahikStatuses->groupBy('asnaf_category');

        $simulationList = [];
        $asnafSummaries = [];

        $categories = ['fakir', 'miskin', 'amil', 'muallaf', 'riqab', 'gharim', 'fisabilillah', 'ibnu_sabil'];

        foreach ($categories as $category) {
            $pMoney = $moneySettings[$category] ?? 0.00;
            $pRice = $riceSettings[$category] ?? 0.00;
            
            $mustahiksInAsnaf = $grouped->get($category, collect());
            
            // Total allocation for this asnaf category
            $asnafAllocatedMoney = $totalMoney * ($pMoney / 100);
            $asnafAllocatedRice = $totalRice * ($pRice / 100);

            // Separate custom overrides vs regular
            $customMoneySum = 0;
            $customRiceSum = 0;
            $regularCount = 0;

            foreach ($mustahiksInAsnaf as $ms) {
                if ($ms->custom_percentage !== null) {
                    $customMoneySum += $totalMoney * ($ms->custom_percentage / 100);
                    $customRiceSum += $totalRice * ($ms->custom_percentage / 100);
                } elseif ($ms->custom_amount_money !== null || $ms->custom_amount_rice !== null) {
                    $customMoneySum += (float) ($ms->custom_amount_money ?? 0);
                    $customRiceSum += (float) ($ms->custom_amount_rice ?? 0);
                } else {
                    $regularCount++;
                }
            }

            // Remaining to be divided equally among regular mustahiks
            $remainingMoney = max(0.00, $asnafAllocatedMoney - $customMoneySum);
            $remainingRice = max(0.00, $asnafAllocatedRice - $customRiceSum);

            $regularShareMoney = $regularCount > 0 ? round($remainingMoney / $regularCount, 2) : 0.00;
            $regularShareRice = $regularCount > 0 ? round($remainingRice / $regularCount, 2) : 0.00;

            $asnafDistributedMoneySum = 0;
            $asnafDistributedRiceSum = 0;

            foreach ($mustahiksInAsnaf as $ms) {
                $calcMoney = 0.00;
                $calcRice = 0.00;
                $isCustom = false;

                if ($ms->custom_percentage !== null) {
                    $calcMoney = round($totalMoney * ($ms->custom_percentage / 100), 2);
                    $calcRice = round($totalRice * ($ms->custom_percentage / 100), 2);
                    $isCustom = true;
                } elseif ($ms->custom_amount_money !== null || $ms->custom_amount_rice !== null) {
                    $calcMoney = (float) ($ms->custom_amount_money ?? 0);
                    $calcRice = (float) ($ms->custom_amount_rice ?? 0);
                    $isCustom = true;
                } else {
                    $calcMoney = $regularShareMoney;
                    $calcRice = $regularShareRice;
                }

                $asnafDistributedMoneySum += $calcMoney;
                $asnafDistributedRiceSum += $calcRice;

                $simulationList[] = [
                    'mustahik_id' => $ms->mustahik_id,
                    'name' => $ms->mustahik->name,
                    'nik' => $ms->mustahik->nik,
                    'asnaf_category' => $category,
                    'is_custom' => $isCustom,
                    'status' => $ms->status,
                    'allocated_money' => $calcMoney,
                    'allocated_rice' => $calcRice,
                ];
            }

            $asnafSummaries[$category] = [
                'percentage_money' => $pMoney,
                'percentage_rice' => $pRice,
                'total_mustahik' => $mustahiksInAsnaf->count(),
                'allocated' => [
                    'money' => round($asnafAllocatedMoney, 2),
                    'rice' => round($asnafAllocatedRice, 2),
                ],
                'distributed' => [
                    'money' => round($asnafDistributedMoneySum, 2),
                    'rice' => round($asnafDistributedRiceSum, 2),
                ],
            ];
        }

        return [
            'year' => $year,
            'totals' => [
                'money' => $totalMoney,
                'rice' => $totalRice,
            ],
            'asnaf_summaries' => $asnafSummaries,
            'mustahik_distributions' => $simulationList,
        ];
    }

    /**
     * Execute distribution of zakat for a year
     */
    public function executeDistribution(int $year, int $userId): array
    {
        return DB::transaction(function () use ($year, $userId) {
            // Check if already distributed in this year for any mustahik
            $existingCount = ZakatDistribution::where('year', $year)->count();
            if ($existingCount > 0) {
                throw new \Exception("Zakat untuk tahun {$year} sudah pernah disalurkan. Anda tidak dapat melakukan penyaluran ulang.");
            }

            // Run simulation calculation
            $simulation = $this->calculateDistributionSimulation($year);
            $distributions = $simulation['mustahik_distributions'];

            $insertedCount = 0;
            $now = Carbon::now()->toDateString();

            foreach ($distributions as $item) {
                // If they are eligible and allocation is greater than 0
                if ($item['allocated_money'] > 0 || $item['allocated_rice'] > 0) {
                    ZakatDistribution::create([
                        'mustahik_id' => $item['mustahik_id'],
                        'year' => $year,
                        'amount_money' => $item['allocated_money'],
                        'amount_rice' => $item['allocated_rice'],
                        'notes' => 'Penyaluran Zakat ' . $year . ($item['is_custom'] ? ' (Kustom)' : ''),
                        'recorded_by' => $userId,
                        'distributed_at' => $now,
                    ]);

                    // Update yearly status to 'sudah_menerima'
                    MustahikYearlyStatus::where('mustahik_id', $item['mustahik_id'])
                        ->where('year', $year)
                        ->update(['status' => 'sudah_menerima']);

                    $insertedCount++;
                }
            }

            return [
                'success' => true,
                'message' => "Berhasil menyalurkan zakat kepada {$insertedCount} mustahik",
                'distributed_count' => $insertedCount,
            ];
        });
    }

    /**
     * Get distribution history list for a year
     */
    public function getDistributionHistory(array $filters = [], int $perPage = 20)
    {
        $year = $filters['year'] ?? now()->year;
        
        $query = ZakatDistribution::with(['mustahik', 'recordedBy'])
            ->where('year', $year)
            ->orderBy('distributed_at', 'desc')
            ->orderBy('created_at', 'desc');

        if (!empty($filters['search'])) {
            $search = $filters['search'];
            $query->whereHas('mustahik', function ($q) use ($search) {
                $q->where('name', 'like', "%{$search}%");
            });
        }

        return $query->paginate($perPage);
    }
}
