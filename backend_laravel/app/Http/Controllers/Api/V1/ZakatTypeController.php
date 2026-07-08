<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\ZakatTypeResource;
use App\Models\ZakatType;
use Illuminate\Http\JsonResponse;

class ZakatTypeController extends Controller
{
    /**
     * Get all active zakat types
     */
    public function index(): JsonResponse
    {
        $types = ZakatType::active()->get();

        return response()->json([
            'success' => true,
            'message' => 'Zakat types retrieved successfully',
            'data' => ZakatTypeResource::collection($types),
        ], 200);
    }
}
