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
        Schema::create('zakat_distribution_settings', function (Blueprint $table) {
            $table->id();
            $table->integer('year');
            $table->string('asnaf_category'); // e.g. fakir, miskin, amil, muallaf, riqab, gharim, fisabilillah, ibnu_sabil
            $table->decimal('percentage', 5, 2); // e.g. 20.00 representing 20%
            $table->timestamps();

            // Unique category per year
            $table->unique(['year', 'asnaf_category']);
            
            // Index
            $table->index('year');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('zakat_distribution_settings');
    }
};
