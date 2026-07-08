<?php

namespace App\Services;

use App\Models\ZakatTransaction;
use App\Models\Muzakki;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;

class DashboardService
{
    /**
     * Get dashboard statistics
     */
    public function getStats(): array
    {
        return [
            'today' => $this->getTodayStats(),
            'month' => $this->getMonthStats(),
            'quick_info' => $this->getQuickInfo(),
        ];
    }

    /**
     * Get today's statistics
     */
    private function getTodayStats(): array
    {
        $today = Carbon::today();
        
        $transactions = ZakatTransaction::whereDate('payment_date', $today)->get();
        
        return [
            'total_transactions' => $transactions->count(),
            'total_people' => $transactions->sum('number_of_people'),
            'total_money' => (float) $transactions->sum('amount_money'),
            'total_rice' => (float) $transactions->sum('amount_rice'),
        ];
    }

    /**
     * Get current month statistics
     */
    private function getMonthStats(): array
    {
        $startOfMonth = Carbon::now()->startOfMonth();
        $endOfMonth = Carbon::now()->endOfMonth();
        
        $transactions = ZakatTransaction::whereBetween('payment_date', [$startOfMonth, $endOfMonth])->get();
        
        $muzakkiIds = $transactions->pluck('muzakki_id')->unique();
        
        // Get last month for trend comparison
        $lastMonthStart = Carbon::now()->subMonth()->startOfMonth();
        $lastMonthEnd = Carbon::now()->subMonth()->endOfMonth();
        $lastMonthCount = ZakatTransaction::whereBetween('payment_date', [$lastMonthStart, $lastMonthEnd])->count();
        
        $trend = 0;
        if ($lastMonthCount > 0) {
            $trend = (($transactions->count() - $lastMonthCount) / $lastMonthCount) * 100;
        }
        
        return [
            'total_transactions' => $transactions->count(),
            'total_muzakki' => $muzakkiIds->count(),
            'total_money' => (float) $transactions->sum('amount_money'),
            'total_rice' => (float) $transactions->sum('amount_rice'),
            'trend' => round($trend, 1),
            'trend_direction' => $trend >= 0 ? 'up' : 'down',
        ];
    }

    /**
     * Get quick info
     */
    private function getQuickInfo(): array
    {
        return [
            'total_muzakki' => Muzakki::count(),
            'total_all_transactions' => ZakatTransaction::count(),
        ];
    }
}
