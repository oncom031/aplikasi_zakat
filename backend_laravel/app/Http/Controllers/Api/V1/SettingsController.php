<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Settings\UpdateSettingsRequest;
use App\Services\SettingsService;
use Illuminate\Http\JsonResponse;

class SettingsController extends Controller
{
    public function __construct(
        protected SettingsService $settingsService
    ) {}

    /**
     * Get all settings
     */
    public function index(): JsonResponse
    {
        $settings = $this->settingsService->getAllSettings();

        return response()->json([
            'success' => true,
            'message' => 'Settings retrieved successfully',
            'data' => $settings,
        ], 200);
    }

    /**
     * Update settings (admin only)
     */
    public function update(UpdateSettingsRequest $request): JsonResponse
    {
        try {
            $settings = $this->settingsService->updateSettings($request->validated());

            return response()->json([
                'success' => true,
                'message' => 'Pengaturan berhasil diperbarui',
                'data' => $settings,
            ], 200);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal memperbarui pengaturan: ' . $e->getMessage(),
            ], 500);
        }
    }
}
