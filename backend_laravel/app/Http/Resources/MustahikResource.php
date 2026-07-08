<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class MustahikResource extends JsonResource
{
    /**
     * Transform the resource into an array.
     */
    public function toArray(Request $request): array
    {
        $yearlyStatus = $this->relationLoaded('yearlyStatuses') ? $this->yearlyStatuses->first() : null;

        return [
            'id' => $this->id,
            'name' => $this->name,
            'nik' => $this->nik,
            'phone' => $this->phone,
            'address' => $this->address,
            'created_at' => $this->created_at?->format('Y-m-d H:i:s'),
            'updated_at' => $this->updated_at?->format('Y-m-d H:i:s'),
            
            // Year-specific data (appended if loaded)
            'year' => $yearlyStatus ? $yearlyStatus->year : null,
            'asnaf_category' => $yearlyStatus ? $yearlyStatus->asnaf_category : null,
            'status' => $yearlyStatus ? $yearlyStatus->status : null,
            'notes' => $yearlyStatus ? $yearlyStatus->notes : null,
            
            // List of all statuses (if relation is loaded recursively)
            'all_yearly_statuses' => $this->relationLoaded('yearlyStatuses') && $this->yearlyStatuses->count() > 1
                ? $this->yearlyStatuses->map(function ($status) {
                    return [
                        'id' => $status->id,
                        'year' => $status->year,
                        'asnaf_category' => $status->asnaf_category,
                        'status' => $status->status,
                        'notes' => $status->notes,
                    ];
                  })
                : null,
        ];
    }
}
