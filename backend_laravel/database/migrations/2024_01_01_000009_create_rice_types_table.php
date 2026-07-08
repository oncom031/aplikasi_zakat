<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('rice_types', function (Blueprint $table) {
            $table->id();
            $table->string('name'); // Nama jenis beras (e.g., Beras A, Beras B)
            $table->decimal('price_per_kg', 15, 2); // Harga per kg
            $table->boolean('is_active')->default(true);
            $table->integer('sort_order')->default(0); // Untuk urutan tampilan
            $table->timestamps();
            
            $table->index('is_active');
            $table->index('sort_order');
        });
        
        // Add rice_type_id and infaq_amount to zakat_transactions
        Schema::table('zakat_transactions', function (Blueprint $table) {
            $table->foreignId('rice_type_id')->nullable()->after('zakat_type_id')->constrained('rice_types')->onDelete('set null');
            $table->decimal('infaq_amount', 15, 2)->default(0)->after('amount_money')->comment('Jumlah infaq/shadaqah');
            
            $table->index('rice_type_id');
        });
    }

    public function down(): void
    {
        Schema::table('zakat_transactions', function (Blueprint $table) {
            $table->dropForeign(['rice_type_id']);
            $table->dropColumn(['rice_type_id', 'infaq_amount']);
        });
        
        Schema::dropIfExists('rice_types');
    }
};
