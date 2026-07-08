<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Mustahik\SaveMustahikRequest;
use App\Http\Resources\MustahikResource;
use App\Services\MustahikService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class MustahikController extends Controller
{
    public function __construct(
        protected MustahikService $mustahikService
    ) {}

    /**
     * Get paginated mustahiks with optional filtering
     */
    public function index(Request $request): JsonResponse
    {
        $filters = [
            'search' => $request->input('search'),
            'year' => $request->input('year', now()->year),
            'asnaf_category' => $request->input('asnaf_category'),
            'status' => $request->input('status'),
            'year_only' => $request->boolean('year_only', true), // Default to only showing registered mustahiks for that year
        ];

        $perPage = $request->input('per_page', 20);

        $mustahiks = $this->mustahikService->getMustahiks($filters, $perPage);

        return response()->json([
            'success' => true,
            'message' => 'Data mustahik berhasil diambil',
            'data' => MustahikResource::collection($mustahiks),
            'meta' => [
                'current_page' => $mustahiks->currentPage(),
                'last_page' => $mustahiks->lastPage(),
                'per_page' => $mustahiks->perPage(),
                'total' => $mustahiks->total(),
            ],
        ], 200);
    }

    /**
     * Store or update a Mustahik and their yearly status
     */
    public function store(SaveMustahikRequest $request): JsonResponse
    {
        try {
            $mustahik = $this->mustahikService->createOrUpdateMustahik($request->validated());

            return response()->json([
                'success' => true,
                'message' => 'Data mustahik berhasil disimpan',
                'data' => new MustahikResource($mustahik),
            ], 201);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal menyimpan data mustahik: ' . $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Get mustahik details
     */
    public function show(int $id, Request $request): JsonResponse
    {
        $year = $request->input('year');
        
        $mustahik = $this->mustahikService->getMustahikById($id);

        if (!$mustahik) {
            return response()->json([
                'success' => false,
                'message' => 'Mustahik tidak ditemukan',
            ], 404);
        }

        // If specific year is requested, load that yearly status relation
        if ($year) {
            $mustahik->load(['yearlyStatuses' => function ($q) use ($year) {
                $q->where('year', $year);
            }]);
        }

        return response()->json([
            'success' => true,
            'message' => 'Detail mustahik berhasil diambil',
            'data' => new MustahikResource($mustahik),
        ], 200);
    }

    /**
     * Update mustahik (same logic as store since it supports upsert by NIK/phone,
     * but here we route by specific ID to modify the existing profile/yearly status)
     */
    public function update(SaveMustahikRequest $request, int $id): JsonResponse
    {
        try {
            $data = $request->validated();
            
            // First verify it exists
            $mustahik = $this->mustahikService->getMustahikById($id);
            if (!$mustahik) {
                return response()->json([
                    'success' => false,
                    'message' => 'Mustahik tidak ditemukan',
                ], 404);
            }

            // Perform upsert with current data merged
            $updatedMustahik = $this->mustahikService->createOrUpdateMustahik(array_merge($data, [
                'nik' => $data['nik'] ?? $mustahik->nik,
                'phone' => $data['phone'] ?? $mustahik->phone,
            ]));

            return response()->json([
                'success' => true,
                'message' => 'Data mustahik berhasil diupdate',
                'data' => new MustahikResource($updatedMustahik),
            ], 200);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal mengupdate data mustahik: ' . $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Delete Mustahik profile and all history (admin only)
     */
    public function destroy(Request $request, int $id): JsonResponse
    {
        if (!$request->user()->isAdmin()) {
            return response()->json([
                'success' => false,
                'message' => 'Anda tidak memiliki akses untuk menghapus data ini',
            ], 403);
        }

        $deleted = $this->mustahikService->deleteMustahik($id);

        if (!$deleted) {
            return response()->json([
                'success' => false,
                'message' => 'Mustahik tidak ditemukan',
            ], 404);
        }

        return response()->json([
            'success' => true,
            'message' => 'Data mustahik berhasil dihapus',
        ], 200);
    }

    /**
     * Delete yearly status of mustahik for a specific year (admin only)
     */
    public function destroyYearlyStatus(Request $request, int $id, int $year): JsonResponse
    {
        if (!$request->user()->isAdmin()) {
            return response()->json([
                'success' => false,
                'message' => 'Anda tidak memiliki akses untuk menghapus data ini',
            ], 403);
        }

        $deleted = $this->mustahikService->deleteYearlyStatus($id, $year);

        if (!$deleted) {
            return response()->json([
                'success' => false,
                'message' => 'Status tahunan mustahik tidak ditemukan',
            ], 404);
        }

        return response()->json([
            'success' => true,
            'message' => 'Status tahunan mustahik berhasil dihapus',
        ], 200);
    }
}
