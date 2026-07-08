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
        Schema::create('zakat_distributions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('mustahik_id')->constrained('mustahiks')->restrictOnDelete();
            $table->integer('year');
            $table->decimal('amount_money', 15, 2)->default(0);
            $table->decimal('amount_rice', 10, 2)->default(0);
            $table->text('notes')->nullable();
            $table->foreignId('recorded_by')->constrained('users')->restrictOnDelete();
            $table->date('distributed_at');
            $table->timestamps();

            // Indexes for better query performance
            $table->index('mustahik_id');
            $table->index('year');
            $table->index('distributed_at');
            
            // Unique mustahik distribution per year
            $table->unique(['mustahik_id', 'year']);
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('zakat_distributions');
    }
};
