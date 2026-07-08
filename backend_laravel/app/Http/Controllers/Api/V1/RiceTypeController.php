<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\RiceType;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class RiceTypeController extends Controller
{
    /**
     * Get all active rice types
     */
    public function index(): JsonResponse
    {
        $riceTypes = RiceType::active()->ordered()->get();

        return response()->json([
            'success' => true,
            'data' => $riceTypes->map(function ($type) {
                return [
                    'id' => $type->id,
                    'name' => $type->name,
                    'price_per_kg' => $type->price_per_kg,
                    'formatted_price' => $type->formatted_price,
                    'sort_order' => $type->sort_order,
                    'is_active' => $type->is_active,
                ];
            }),
        ]);
    }

    /**
     * Get all rice types (including inactive) - Admin only
     */
    public function all(): JsonResponse
    {
        $riceTypes = RiceType::ordered()->get();

        return response()->json([
            'success' => true,
            'data' => $riceTypes->map(function ($type) {
                return [
                    'id' => $type->id,
                    'name' => $type->name,
                    'price_per_kg' => $type->price_per_kg,
                    'formatted_price' => $type->formatted_price,
                    'sort_order' => $type->sort_order,
                    'is_active' => $type->is_active,
                ];
            }),
        ]);
    }

    /**
     * Create new rice type - Admin only
     */
    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'name' => 'required|string|max:255',
            'price_per_kg' => 'required|numeric|min:1000',
        ]);

        // Get the highest sort_order and add 1
        $maxSortOrder = RiceType::max('sort_order') ?? 0;

        $riceType = RiceType::create([
            'name' => $validated['name'],
            'price_per_kg' => $validated['price_per_kg'],
            'sort_order' => $maxSortOrder + 1,
            'is_active' => true,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Jenis beras berhasil ditambahkan',
            'data' => [
                'id' => $riceType->id,
                'name' => $riceType->name,
                'price_per_kg' => $riceType->price_per_kg,
                'formatted_price' => $riceType->formatted_price,
                'sort_order' => $riceType->sort_order,
                'is_active' => $riceType->is_active,
            ],
        ], 201);
    }

    /**
     * Update rice type - Admin only
     */
    public function update(Request $request, int $id): JsonResponse
    {
        $riceType = RiceType::find($id);

        if (!$riceType) {
            return response()->json([
                'success' => false,
                'message' => 'Jenis beras tidak ditemukan',
            ], 404);
        }

        $validated = $request->validate([
            'name' => 'required|string|max:255',
            'price_per_kg' => 'required|numeric|min:1000',
        ]);

        $riceType->update([
            'name' => $validated['name'],
            'price_per_kg' => $validated['price_per_kg'],
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Jenis beras berhasil diupdate',
            'data' => [
                'id' => $riceType->id,
                'name' => $riceType->name,
                'price_per_kg' => $riceType->price_per_kg,
                'formatted_price' => $riceType->formatted_price,
                'sort_order' => $riceType->sort_order,
                'is_active' => $riceType->is_active,
            ],
        ]);
    }

    /**
     * Toggle active status - Admin only
     */
    public function toggleActive(int $id): JsonResponse
    {
        $riceType = RiceType::find($id);

        if (!$riceType) {
            return response()->json([
                'success' => false,
                'message' => 'Jenis beras tidak ditemukan',
            ], 404);
        }

        $riceType->update([
            'is_active' => !$riceType->is_active,
        ]);

        return response()->json([
            'success' => true,
            'message' => $riceType->is_active ? 'Jenis beras diaktifkan' : 'Jenis beras dinonaktifkan',
            'data' => [
                'id' => $riceType->id,
                'is_active' => $riceType->is_active,
            ],
        ]);
    }

    /**
     * Delete rice type - Admin only
     */
    public function destroy(int $id): JsonResponse
    {
        $riceType = RiceType::find($id);

        if (!$riceType) {
            return response()->json([
                'success' => false,
                'message' => 'Jenis beras tidak ditemukan',
            ], 404);
        }

        // Check if rice type is used in transactions
        $usedCount = $riceType->transactions()->count();
        if ($usedCount > 0) {
            return response()->json([
                'success' => false,
                'message' => "Jenis beras tidak dapat dihapus karena sudah digunakan di {$usedCount} transaksi",
            ], 400);
        }

        $riceType->delete();

        return response()->json([
            'success' => true,
            'message' => 'Jenis beras berhasil dihapus',
        ]);
    }

    /**
     * Reorder rice types - Admin only
     */
    public function reorder(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'items' => 'required|array',
            'items.*.id' => 'required|exists:rice_types,id',
            'items.*.sort_order' => 'required|integer|min:0',
        ]);

        foreach ($validated['items'] as $item) {
            RiceType::where('id', $item['id'])->update([
                'sort_order' => $item['sort_order'],
            ]);
        }

        return response()->json([
            'success' => true,
            'message' => 'Urutan berhasil diupdate',
        ]);
    }
}
