<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ZakatDistributionResource extends JsonResource
{
    /**
     * Transform the resource into an array.
     */
    public function toArray(Request $request): array
    {
        // Find asnaf category for the specific year of this distribution
        $year = $this->year;
        $yearlyStatus = $this->mustahik?->yearlyStatuses?->first(function ($status) use ($year) {
            return $status->year == $year;
        });

        return [
            'id' => $this->id,
            'mustahik_id' => $this->mustahik_id,
            'mustahik_name' => $this->mustahik?->name,
            'nik' => $this->mustahik?->nik,
            'asnaf_category' => $yearlyStatus ? $yearlyStatus->asnaf_category : null,
            'year' => $this->year,
            'amount_money' => (float) $this->amount_money,
            'amount_rice' => (float) $this->amount_rice,
            'notes' => $this->notes,
            'recorded_by' => $this->recordedBy?->name,
            'distributed_at' => $this->distributed_at?->format('Y-m-d'),
            'created_at' => $this->created_at?->format('Y-m-d H:i:s'),
        ];
    }
}
