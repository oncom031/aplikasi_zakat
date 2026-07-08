<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ZakatTransactionResource extends JsonResource
{
    /**
     * Transform the resource into an array.
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'transaction_code' => $this->transaction_code,
            'muzakki' => new MuzakkiResource($this->whenLoaded('muzakki')),
            'zakat_type' => [
                'id' => $this->zakatType->id,
                'name' => $this->zakatType->name,
                'slug' => $this->zakatType->slug,
            ],
            'payment_type' => $this->payment_type,
            'number_of_people' => $this->number_of_people,
            'amount_rice' => (float) $this->amount_rice,
            'amount_money' => (float) $this->amount_money,
            'formatted_amount' => $this->formatted_amount,
            'equivalent_amount' => $this->equivalent_amount,
            'payment_date' => $this->payment_date?->format('Y-m-d'),
            'payment_date_formatted' => $this->payment_date?->format('d M Y'),
            'notes' => $this->notes,
            'recorded_by' => [
                'id' => $this->recordedBy->id,
                'name' => $this->recordedBy->name,
                'role' => $this->recordedBy->role,
            ],
            'created_at' => $this->created_at?->format('Y-m-d H:i:s'),
            'created_at_formatted' => $this->created_at?->format('d M Y, H:i'),
        ];
    }
}
