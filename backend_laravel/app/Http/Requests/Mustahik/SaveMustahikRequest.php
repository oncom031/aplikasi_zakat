<?php

namespace App\Http\Requests\Mustahik;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Contracts\Validation\Validator;
use Illuminate\Http\Exceptions\HttpResponseException;

class SaveMustahikRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     */
    public function authorize(): bool
    {
        return true;
    }

    /**
     * Get the validation rules that apply to the request.
     */
    public function rules(): array
    {
        return [
            // Profile data
            'name' => ['required', 'string', 'min:3', 'max:255'],
            'nik' => ['nullable', 'string', 'size:16', 'regex:/^[0-9]+$/'],
            'phone' => ['nullable', 'string', 'min:10', 'max:15', 'regex:/^[0-9]+$/'],
            'address' => ['nullable', 'string', 'max:500'],
            
            // Yearly status data
            'year' => ['required', 'integer', 'min:2000', 'max:2100'],
            'asnaf_category' => ['required', 'in:fakir,miskin,amil,muallaf,riqab,gharim,fisabilillah,ibnu_sabil'],
            'status' => ['nullable', 'in:layak,tidak_layak,sudah_menerima'],
            'notes' => ['nullable', 'string', 'max:500'],
        ];
    }

    /**
     * Get custom messages for validator errors.
     */
    public function messages(): array
    {
        return [
            'name.required' => 'Nama mustahik wajib diisi',
            'name.min' => 'Nama mustahik minimal 3 karakter',
            'nik.size' => 'NIK harus 16 digit',
            'nik.regex' => 'NIK harus berupa angka',
            'phone.regex' => 'No. HP harus berupa angka',
            'phone.min' => 'No. HP minimal 10 digit',
            'phone.max' => 'No. HP maksimal 15 digit',
            'year.required' => 'Tahun wajib diisi',
            'asnaf_category.required' => 'Kategori asnaf wajib dipilih',
            'asnaf_category.in' => 'Kategori asnaf tidak valid',
            'status.in' => 'Status tidak valid',
            'notes.max' => 'Catatan maksimal 500 karakter',
        ];
    }

    /**
     * Handle a failed validation attempt.
     */
    protected function failedValidation(Validator $validator)
    {
        throw new HttpResponseException(
            response()->json([
                'success' => false,
                'message' => 'Validasi gagal',
                'errors' => $validator->errors()
            ], 422)
        );
    }
}
