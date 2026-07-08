<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\ZakatTransaction\StoreZakatTransactionRequest;
use App\Http\Requests\ZakatTransaction\UpdateZakatTransactionRequest;
use App\Http\Resources\ZakatTransactionResource;
use App\Services\ZakatTransactionService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ZakatTransactionController extends Controller
{
    public function __construct(
        protected ZakatTransactionService $transactionService
    ) {}

    /**
     * Get paginated transactions
     */
    public function index(Request $request): JsonResponse
    {
        $filters = [
            'search' => $request->input('search'),
            'payment_type' => $request->input('type'),
            'from' => $request->input('from'),
            'to' => $request->input('to'),
            'zakat_type_id' => $request->input('zakat_type_id'),
        ];

        $perPage = $request->input('per_page', 20);

        $transactions = $this->transactionService->getTransactions($filters, $perPage);

        return response()->json([
            'success' => true,
            'message' => 'Transactions retrieved successfully',
            'data' => ZakatTransactionResource::collection($transactions),
            'meta' => [
                'current_page' => $transactions->currentPage(),
                'last_page' => $transactions->lastPage(),
                'per_page' => $transactions->perPage(),
                'total' => $transactions->total(),
            ],
        ], 200);
    }

    /**
     * Store new transaction
     */
    public function store(StoreZakatTransactionRequest $request): JsonResponse
    {
        try {
            $transaction = $this->transactionService->createTransaction(
                $request->validated(),
                $request->user()->id
            );

            return response()->json([
                'success' => true,
                'message' => 'Transaksi berhasil disimpan',
                'data' => new ZakatTransactionResource($transaction),
            ], 201);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal menyimpan transaksi: ' . $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Get transaction by ID
     */
    public function show(int $id): JsonResponse
    {
        $transaction = $this->transactionService->getTransactionById($id);

        if (!$transaction) {
            return response()->json([
                'success' => false,
                'message' => 'Transaksi tidak ditemukan',
            ], 404);
        }

        return response()->json([
            'success' => true,
            'message' => 'Transaction retrieved successfully',
            'data' => new ZakatTransactionResource($transaction),
        ], 200);
    }

    /**
     * Update transaction
     */
    public function update(UpdateZakatTransactionRequest $request, int $id): JsonResponse
    {
        try {
            $transaction = $this->transactionService->updateTransaction($id, $request->validated());

            if (!$transaction) {
                return response()->json([
                    'success' => false,
                    'message' => 'Transaksi tidak ditemukan',
                ], 404);
            }

            return response()->json([
                'success' => true,
                'message' => 'Transaksi berhasil diupdate',
                'data' => new ZakatTransactionResource($transaction),
            ], 200);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal mengupdate transaksi: ' . $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Delete transaction
     */
    public function destroy(Request $request, int $id): JsonResponse
    {
        // Only admin can delete
        if (!$request->user()->isAdmin()) {
            return response()->json([
                'success' => false,
                'message' => 'Anda tidak memiliki akses untuk menghapus transaksi',
            ], 403);
        }

        $deleted = $this->transactionService->deleteTransaction($id);

        if (!$deleted) {
            return response()->json([
                'success' => false,
                'message' => 'Transaksi tidak ditemukan',
            ], 404);
        }

        return response()->json([
            'success' => true,
            'message' => 'Transaksi berhasil dihapus',
        ], 200);
    }

    /**
     * Calculate suggested amount
     */
    public function calculate(Request $request): JsonResponse
    {
        $request->validate([
            'number_of_people' => 'required|integer|min:1',
            'payment_type' => 'required|in:beras,uang',
            'rice_type_id' => 'nullable|exists:rice_types,id',
        ]);

        $calculation = $this->transactionService->calculateSuggestedAmount(
            $request->input('number_of_people'),
            $request->input('payment_type'),
            $request->input('rice_type_id')
        );

        return response()->json([
            'success' => true,
            'message' => 'Calculation successful',
            'data' => $calculation,
        ], 200);
    }
}
