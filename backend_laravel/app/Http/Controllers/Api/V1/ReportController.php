<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Services\ReportService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ReportController extends Controller
{
    public function __construct(
        protected ReportService $reportService
    ) {}

    /**
     * Get annual report
     */
    public function annual(Request $request): JsonResponse
    {
        $year = $request->input('year', now()->year);

        $report = $this->reportService->getAnnualReport((int) $year);

        return response()->json([
            'success' => true,
            'message' => 'Annual report retrieved successfully',
            'data' => $report,
        ], 200);
    }
}
