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
        Schema::create('mustahik_yearly_statuses', function (Blueprint $table) {
            $table->id();
            $table->foreignId('mustahik_id')->constrained('mustahiks')->cascadeOnDelete();
            $table->integer('year');
            $table->string('asnaf_category'); // e.g. fakir, miskin, amil, muallaf, riqab, gharim, fisabilillah, ibnu_sabil
            $table->string('status')->default('layak'); // e.g. layak, tidak_layak, sudah_menerima
            $table->text('notes')->nullable();
            $table->timestamps();

            // Unique combination of mustahik and year
            $table->unique(['mustahik_id', 'year']);
            
            // Indexes
            $table->index('year');
            $table->index('asnaf_category');
            $table->index('status');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('mustahik_yearly_statuses');
    }
};
