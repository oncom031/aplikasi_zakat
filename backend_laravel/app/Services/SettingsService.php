<?php

namespace App\Services;

use App\Models\ZakatSetting;

class SettingsService
{
    /**
     * Get all settings
     */
    public function getAllSettings(): array
    {
        return [
            'fitrah_rice_per_person' => (float) ZakatSetting::getValue('fitrah_rice_per_person', 2.5),
        ];
    }

    /**
     * Update settings
     */
    public function updateSettings(array $data): array
    {
        if (isset($data['fitrah_rice_per_person'])) {
            ZakatSetting::setValue(
                'fitrah_rice_per_person',
                $data['fitrah_rice_per_person'],
                'Jumlah beras zakat fitrah per jiwa dalam kilogram'
            );
        }

        return $this->getAllSettings();
    }
}
