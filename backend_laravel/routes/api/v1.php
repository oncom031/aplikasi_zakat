<?php

use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\DashboardController;
use App\Http\Controllers\Api\V1\ZakatTransactionController;
use App\Http\Controllers\Api\V1\ZakatTypeController;
use App\Http\Controllers\Api\V1\RiceTypeController;
use App\Http\Controllers\Api\V1\ReportController;
use App\Http\Controllers\Api\V1\SettingsController;
use App\Http\Controllers\Api\V1\MustahikController;
use App\Http\Controllers\Api\V1\ZakatDistributionController;
use App\Http\Controllers\Api\V1\UserController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| API V1 Routes
|--------------------------------------------------------------------------
*/

Route::prefix('v1')->group(function () {
    
    // Public routes (no authentication required)
    Route::prefix('auth')->group(function () {
        Route::post('login', [AuthController::class, 'login']);
    });

    // Protected routes (authentication required)
    Route::middleware(['auth:sanctum', 'check.user.active'])->group(function () {
        
        // Auth endpoints
        Route::prefix('auth')->group(function () {
            Route::post('logout', [AuthController::class, 'logout']);
            Route::post('logout-all', [AuthController::class, 'logoutAll']);
            Route::get('profile', [AuthController::class, 'profile']);
            Route::post('profile/update', [AuthController::class, 'updateProfile']);
            Route::post('refresh-token', [AuthController::class, 'refreshToken']);
        });

        // Dashboard
        Route::get('dashboard', [DashboardController::class, 'index']);

        // Zakat Types (Master Data)
        Route::get('zakat-types', [ZakatTypeController::class, 'index']);

        // Rice Types (Master Data)
        Route::get('rice-types', [RiceTypeController::class, 'index']);
        
        // Rice Types Management (Admin only)
        Route::prefix('rice-types')->middleware('check.admin')->group(function () {
            Route::get('all', [RiceTypeController::class, 'all']);
            Route::post('/', [RiceTypeController::class, 'store']);
            Route::put('{id}', [RiceTypeController::class, 'update']);
            Route::delete('{id}', [RiceTypeController::class, 'destroy']);
            Route::post('{id}/toggle', [RiceTypeController::class, 'toggleActive']);
            Route::post('reorder', [RiceTypeController::class, 'reorder']);
        });

        // Zakat Transactions
        Route::prefix('zakat-transactions')->group(function () {
            Route::get('/', [ZakatTransactionController::class, 'index']);
            Route::post('/', [ZakatTransactionController::class, 'store']);
            Route::get('{id}', [ZakatTransactionController::class, 'show']);
            Route::put('{id}', [ZakatTransactionController::class, 'update']); // Admin only
            Route::delete('{id}', [ZakatTransactionController::class, 'destroy']); // Admin only
            Route::post('calculate', [ZakatTransactionController::class, 'calculate']);
        });

        // Mustahik Management
        Route::prefix('mustahiks')->group(function () {
            Route::get('/', [MustahikController::class, 'index']);
            Route::get('{id}', [MustahikController::class, 'show']);

            Route::middleware('check.admin')->group(function () {
                Route::post('/', [MustahikController::class, 'store']);
                Route::put('{id}', [MustahikController::class, 'update']);
                Route::delete('{id}', [MustahikController::class, 'destroy']);
                Route::delete('{id}/year/{year}', [MustahikController::class, 'destroyYearlyStatus']);
            });
        });

        // Reports
        Route::prefix('reports')->group(function () {
            Route::get('annual', [ReportController::class, 'annual']);
        });

        // Zakat Distribution Management
        Route::prefix('zakat-distributions')->group(function () {
            Route::get('summary', [ZakatDistributionController::class, 'summary']);
            Route::get('settings', [ZakatDistributionController::class, 'getSettings']);
            Route::get('simulation', [ZakatDistributionController::class, 'simulation']);
            Route::get('history', [ZakatDistributionController::class, 'history']);

            Route::middleware('check.admin')->group(function () {
                Route::post('settings', [ZakatDistributionController::class, 'saveSettings']);
                Route::post('execute', [ZakatDistributionController::class, 'execute']);
            });
        });

        // Settings (Admin only)
        Route::prefix('settings')->group(function () {
            Route::get('/', [SettingsController::class, 'index']);
            Route::put('/', [SettingsController::class, 'update']); // Admin only
        });

        // User Management (Admin only)
        Route::prefix('users')->middleware('check.admin')->group(function () {
            Route::get('/', [UserController::class, 'index']);
            Route::post('/', [UserController::class, 'store']);
            Route::get('{id}', [UserController::class, 'show']);
            Route::put('{id}', [UserController::class, 'update']);
            Route::delete('{id}', [UserController::class, 'destroy']);
            Route::post('{id}/toggle', [UserController::class, 'toggleActive']);
        });
    });
});
