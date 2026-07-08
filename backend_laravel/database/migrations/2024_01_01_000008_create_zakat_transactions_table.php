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
        Schema::create('zakat_transactions', function (Blueprint $table) {
            $table->id();
            $table->string('transaction_code', 50)->unique();
            $table->foreignId('muzakki_id')->constrained('muzakkis')->restrictOnDelete();
            $table->foreignId('zakat_type_id')->constrained('zakat_types')->restrictOnDelete();
            $table->enum('payment_type', ['beras', 'uang']);
            $table->integer('number_of_people')->default(1);
            $table->decimal('amount_rice', 10, 2)->default(0)->comment('in kg');
            $table->decimal('amount_money', 15, 2)->default(0)->comment('in Rp');
            $table->date('payment_date');
            $table->text('notes')->nullable();
            $table->foreignId('recorded_by')->constrained('users')->restrictOnDelete();
            $table->timestamps();
            
            // Indexes for better query performance
            $table->index('transaction_code');
            $table->index('payment_date');
            $table->index('zakat_type_id');
            $table->index('recorded_by');
            $table->index('created_at');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('zakat_transactions');
    }
};
