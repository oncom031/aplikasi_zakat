<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\ZakatDistributionResource;
use App\Services\ZakatDistributionService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ZakatDistributionController extends Controller
{
    public function __construct(
        protected ZakatDistributionService $distributionService
    ) {}

    /**
     * Get distribution summary for a year
     */
    public function summary(Request $request): JsonResponse
    {
        $year = $request->input('year', now()->year);
        $summary = $this->distributionService->getYearSummary((int) $year);

        return response()->json([
            'success' => true,
            'message' => 'Ringkasan penyaluran zakat berhasil diambil',
            'data' => $summary,
        ], 200);
    }

    /**
     * Get distribution settings (asnaf percentages) for a year
     */
    public function getSettings(Request $request): JsonResponse
    {
        $year = $request->input('year', now()->year);
        $settings = $this->distributionService->getDistributionSettings((int) $year);

        return response()->json([
            'success' => true,
            'message' => 'Pengaturan persentase asnaf berhasil diambil',
            'data' => $settings,
        ], 200);
    }

    /**
     * Save distribution settings for a year (admin only)
     */
    public function saveSettings(Request $request): JsonResponse
    {
        if (!$request->user()->isAdmin()) {
            return response()->json([
                'success' => false,
                'message' => 'Akses ditolak. Hanya admin yang dapat menyimpan pengaturan.',
            ], 403);
        }

        $request->validate([
            'year' => 'required|integer|min:2000|max:2100',
            'percentages_money' => 'required|array',
            'percentages_money.fakir' => 'required|numeric|min:0|max:100',
            'percentages_money.miskin' => 'required|numeric|min:0|max:100',
            'percentages_money.amil' => 'required|numeric|min:0|max:100',
            'percentages_money.muallaf' => 'required|numeric|min:0|max:100',
            'percentages_money.riqab' => 'required|numeric|min:0|max:100',
            'percentages_money.gharim' => 'required|numeric|min:0|max:100',
            'percentages_money.fisabilillah' => 'required|numeric|min:0|max:100',
            'percentages_money.ibnu_sabil' => 'required|numeric|min:0|max:100',
            'percentages_rice' => 'required|array',
            'percentages_rice.fakir' => 'required|numeric|min:0|max:100',
            'percentages_rice.miskin' => 'required|numeric|min:0|max:100',
            'percentages_rice.amil' => 'required|numeric|min:0|max:100',
            'percentages_rice.muallaf' => 'required|numeric|min:0|max:100',
            'percentages_rice.riqab' => 'required|numeric|min:0|max:100',
            'percentages_rice.gharim' => 'required|numeric|min:0|max:100',
            'percentages_rice.fisabilillah' => 'required|numeric|min:0|max:100',
            'percentages_rice.ibnu_sabil' => 'required|numeric|min:0|max:100',
        ]);

        $year = $request->input('year');
        $percentagesMoney = $request->input('percentages_money');
        $percentagesRice = $request->input('percentages_rice');

        try {
            $settings = $this->distributionService->saveDistributionSettings((int) $year, $percentagesMoney, $percentagesRice);

            return response()->json([
                'success' => true,
                'message' => 'Pengaturan persentase asnaf berhasil disimpan',
                'data' => $settings,
            ], 200);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal menyimpan pengaturan: ' . $e->getMessage(),
            ], 400);
        }
    }

    /**
     * Get distribution simulation / calculation details for a year
     */
    public function simulation(Request $request): JsonResponse
    {
        $year = $request->input('year', now()->year);
        $simulation = $this->distributionService->calculateDistributionSimulation((int) $year);

        return response()->json([
            'success' => true,
            'message' => 'Simulasi perhitungan penyaluran zakat berhasil diambil',
            'data' => $simulation,
        ], 200);
    }

    /**
     * Execute distribution of zakat for a year (admin only)
     */
    public function execute(Request $request): JsonResponse
    {
        if (!$request->user()->isAdmin()) {
            return response()->json([
                'success' => false,
                'message' => 'Akses ditolak. Hanya admin yang dapat mengeksekusi penyaluran.',
            ], 403);
        }

        $request->validate([
            'year' => 'required|integer|min:2000|max:2100',
        ]);

        $year = $request->input('year');

        try {
            $result = $this->distributionService->executeDistribution((int) $year, $request->user()->id);

            return response()->json([
                'success' => true,
                'message' => $result['message'],
                'data' => $result,
            ], 200);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal mengeksekusi penyaluran: ' . $e->getMessage(),
            ], 400);
        }
    }

    /**
     * Get distribution history list
     */
    public function history(Request $request): JsonResponse
    {
        $filters = [
            'year' => $request->input('year', now()->year),
            'search' => $request->input('search'),
        ];

        $perPage = $request->input('per_page', 20);

        $history = $this->distributionService->getDistributionHistory($filters, $perPage);

        return response()->json([
            'success' => true,
            'message' => 'Riwayat penyaluran zakat berhasil diambil',
            'data' => ZakatDistributionResource::collection($history),
            'meta' => [
                'current_page' => $history->currentPage(),
                'last_page' => $history->lastPage(),
                'per_page' => $history->perPage(),
                'total' => $history->total(),
            ],
        ], 200);
    }
}
