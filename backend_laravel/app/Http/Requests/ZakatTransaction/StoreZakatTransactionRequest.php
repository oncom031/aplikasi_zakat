<?php

namespace App\Http\Requests\ZakatTransaction;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Contracts\Validation\Validator;
use Illuminate\Http\Exceptions\HttpResponseException;

class StoreZakatTransactionRequest extends FormRequest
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
            // Muzakki data
            'muzakki_name' => ['required', 'string', 'min:3', 'max:255'],
            'muzakki_nik' => ['nullable', 'string', 'size:16', 'regex:/^[0-9]+$/'],
            'muzakki_phone' => ['nullable', 'string', 'max:20'],
            'muzakki_address' => ['nullable', 'string'],
            
            // Zakat data
            'zakat_type_id' => ['required', 'integer', 'exists:zakat_types,id'],
            'payment_type' => ['required', 'in:beras,uang'],
            'number_of_people' => ['required', 'integer', 'min:1', 'max:100'],
            'amount_rice' => ['required_if:payment_type,beras', 'nullable', 'numeric', 'min:0.1'],
            'amount_money' => ['required_if:payment_type,uang', 'nullable', 'numeric', 'min:1000'],
            'payment_date' => ['required', 'date', 'before_or_equal:' . now()->addDay()->format('Y-m-d'), 'after_or_equal:' . now()->subYear()->format('Y-m-d')],
            'notes' => ['nullable', 'string', 'max:500'],
        ];
    }

    /**
     * Get custom messages for validator errors.
     */
    public function messages(): array
    {
        return [
            // Muzakki
            'muzakki_name.required' => 'Nama muzakki wajib diisi',
            'muzakki_name.min' => 'Nama muzakki minimal 3 karakter',
            'muzakki_nik.size' => 'NIK harus 16 digit',
            'muzakki_nik.regex' => 'NIK harus berupa angka',
            'muzakki_phone.required' => 'No. HP wajib diisi',
            'muzakki_phone.regex' => 'No. HP harus dimulai dengan 08',
            'muzakki_phone.min' => 'No. HP minimal 10 digit',
            'muzakki_address.required' => 'Alamat wajib diisi',
            'muzakki_address.min' => 'Alamat minimal 10 karakter',
            
            // Zakat
            'zakat_type_id.required' => 'Jenis zakat wajib dipilih',
            'zakat_type_id.exists' => 'Jenis zakat tidak valid',
            'payment_type.required' => 'Jenis bayar wajib dipilih',
            'payment_type.in' => 'Jenis bayar harus beras atau uang',
            'number_of_people.required' => 'Jumlah jiwa wajib diisi',
            'number_of_people.min' => 'Jumlah jiwa minimal 1',
            'number_of_people.max' => 'Jumlah jiwa maksimal 100',
            'amount_rice.required_if' => 'Jumlah beras wajib diisi',
            'amount_rice.min' => 'Jumlah beras minimal 0.1 kg',
            'amount_money.required_if' => 'Jumlah uang wajib diisi',
            'amount_money.min' => 'Jumlah uang minimal Rp 1,000',
            'payment_date.required' => 'Tanggal bayar wajib diisi',
            'payment_date.before_or_equal' => 'Tanggal bayar tidak boleh melebihi hari ini',
            'payment_date.after_or_equal' => 'Tanggal bayar tidak boleh lebih dari 1 tahun yang lalu',
            'notes.max' => 'Keterangan maksimal 500 karakter',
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
