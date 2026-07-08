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
        Schema::table('zakat_distribution_settings', function (Blueprint $table) {
            $table->dropColumn('percentage');
            $table->decimal('percentage_money', 5, 2)->default(0.00)->after('asnaf_category');
            $table->decimal('percentage_rice', 5, 2)->default(0.00)->after('percentage_money');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('zakat_distribution_settings', function (Blueprint $table) {
            $table->dropColumn(['percentage_money', 'percentage_rice']);
            $table->decimal('percentage', 5, 2)->default(0.00)->after('asnaf_category');
        });
    }
};
