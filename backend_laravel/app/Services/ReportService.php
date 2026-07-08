<?php

namespace App\Services;

use App\Models\ZakatTransaction;
use App\Models\Muzakki;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;

class ReportService
{
    /**
     * Get annual report
     */
    public function getAnnualReport(int $year): array
    {
        $startDate = Carbon::create($year, 1, 1)->startOfDay();
        $endDate = Carbon::create($year, 12, 31)->endOfDay();

        return [
            'year' => $year,
            'summary' => $this->getYearSummary($startDate, $endDate),
            'monthly' => $this->getMonthlyBreakdown($year),
            'by_payment_type' => $this->getByPaymentType($startDate, $endDate),
            'top_stats' => $this->getTopStats($year),
        ];
    }

    /**
     * Get year summary
     */
    private function getYearSummary(Carbon $startDate, Carbon $endDate): array
    {
        $transactions = ZakatTransaction::whereBetween('payment_date', [$startDate, $endDate])->get();
        
        $muzakkiIds = $transactions->pluck('muzakki_id')->unique();

        return [
            'total_transactions' => $transactions->count(),
            'total_muzakki' => $muzakkiIds->count(),
            'total_money' => (float) $transactions->sum('amount_money'),
            'total_rice' => (float) $transactions->sum('amount_rice'),
            'total_people' => $transactions->sum('number_of_people'),
        ];
    }

    /**
     * Get monthly breakdown
     */
    private function getMonthlyBreakdown(int $year): array
    {
        $monthly = [];

        for ($month = 1; $month <= 12; $month++) {
            $startDate = Carbon::create($year, $month, 1)->startOfMonth();
            $endDate = Carbon::create($year, $month, 1)->endOfMonth();

            $transactions = ZakatTransaction::whereBetween('payment_date', [$startDate, $endDate])->get();
            
            $muzakkiIds = $transactions->pluck('muzakki_id')->unique();

            $monthly[] = [
                'month' => $month,
                'month_name' => $startDate->format('F'),
                'transactions' => $transactions->count(),
                'muzakki' => $muzakkiIds->count(),
                'total_money' => (float) $transactions->sum('amount_money'),
                'total_rice' => (float) $transactions->sum('amount_rice'),
            ];
        }

        return $monthly;
    }

    /**
     * Get statistics by payment type
     */
    private function getByPaymentType(Carbon $startDate, Carbon $endDate): array
    {
        $berasCount = ZakatTransaction::whereBetween('payment_date', [$startDate, $endDate])
            ->where('payment_type', 'beras')
            ->count();

        $uangCount = ZakatTransaction::whereBetween('payment_date', [$startDate, $endDate])
            ->where('payment_type', 'uang')
            ->count();

        $total = $berasCount + $uangCount;

        return [
            'beras' => [
                'count' => $berasCount,
                'percentage' => $total > 0 ? round(($berasCount / $total) * 100, 1) : 0,
            ],
            'uang' => [
                'count' => $uangCount,
                'percentage' => $total > 0 ? round(($uangCount / $total) * 100, 1) : 0,
            ],
        ];
    }

    /**
     * Get top statistics
     */
    private function getTopStats(int $year): array
    {
        $monthlyData = $this->getMonthlyBreakdown($year);
        
        // Find busiest month
        $busiestMonth = collect($monthlyData)->sortByDesc('transactions')->first();
        
        // Calculate average per transaction
        $totalTransactions = collect($monthlyData)->sum('transactions');
        $totalMoney = collect($monthlyData)->sum('total_money');
        $averagePerTransaction = $totalTransactions > 0 ? $totalMoney / $totalTransactions : 0;

        return [
            'busiest_month' => $busiestMonth ? [
                'month' => $busiestMonth['month_name'],
                'transactions' => $busiestMonth['transactions'],
            ] : null,
            'average_per_transaction' => round($averagePerTransaction, 0),
        ];
    }
}
