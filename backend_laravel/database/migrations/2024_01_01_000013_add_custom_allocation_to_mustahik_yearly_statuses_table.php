<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::table('mustahik_yearly_statuses', function (Blueprint $table) {
            $table->decimal('custom_percentage', 5, 2)->nullable()->after('notes')->comment('override percentage of total or category');
            $table->decimal('custom_amount_money', 15, 2)->nullable()->after('custom_percentage')->comment('override money amount');
            $table->decimal('custom_amount_rice', 10, 2)->nullable()->after('custom_amount_money')->comment('override rice amount in kg');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('mustahik_yearly_statuses', function (Blueprint $table) {
            $table->dropColumn(['custom_percentage', 'custom_amount_money', 'custom_amount_rice']);
        });
    }
};
