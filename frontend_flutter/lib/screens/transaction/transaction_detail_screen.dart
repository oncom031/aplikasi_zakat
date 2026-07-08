import 'package:flutter/material.dart';
import '../../models/zakat_transaction.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/zakat_background.dart';

class TransactionDetailScreen extends StatelessWidget {
  final ZakatTransaction transaction;

  const TransactionDetailScreen({
    super.key,
    required this.transaction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ZakatBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Detail Transaksi'),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              // Return true to refresh the calling screen data
              Navigator.pop(context, true);
            },
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.paddingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderCard(context),
              const SizedBox(height: AppSizes.paddingMedium),
              _buildMuzakkiCard(context),
              const SizedBox(height: AppSizes.paddingMedium),
              _buildZakatCard(context),
              const SizedBox(height: AppSizes.paddingMedium),
              _buildPetugasCard(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingLarge),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFF1B5E20)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Kode Transaksi',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.white, size: 14),
                    SizedBox(width: 4),
                    Text(
                      'Sukses',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            transaction.transactionCode,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            transaction.createdAtFormatted,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMuzakkiCard(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muzakki = transaction.muzakki;
    
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingLarge),
      decoration: BoxDecoration(
        color: theme.cardTheme.color ?? Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark ? Colors.blue.shade900.withOpacity(0.2) : Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.person, color: isDark ? Colors.blue.shade300 : Colors.blue.shade700),
              ),
              const SizedBox(width: 12),
              Text('MUZAKKI', style: AppTextStyles.heading3.copyWith(color: theme.colorScheme.onSurface)),
            ],
          ),
          const Divider(height: 24),
          _buildDetailRow(context, 'Nama', muzakki?.name ?? '-'),
          const SizedBox(height: 12),
          _buildDetailRow(context, 'NIK', muzakki?.nik ?? '-'),
          const SizedBox(height: 12),
          _buildDetailRow(context, 'No. HP', Formatters.phone(muzakki?.phone ?? '-')),
          const SizedBox(height: 12),
          _buildDetailRow(context, 'Alamat', muzakki?.address ?? '-'),
        ],
      ),
    );
  }

  Widget _buildZakatCard(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingLarge),
      decoration: BoxDecoration(
        color: theme.cardTheme.color ?? Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark ? Colors.green.shade900.withOpacity(0.2) : Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.payments, color: isDark ? Colors.green.shade300 : Colors.green.shade700),
              ),
              const SizedBox(width: 12),
              Text('ZAKAT FITRAH', style: AppTextStyles.heading3.copyWith(color: theme.colorScheme.onSurface)),
            ],
          ),
          const Divider(height: 24),
          _buildDetailRow(context, 'Jumlah Jiwa', '${transaction.numberOfPeople} orang'),
          const SizedBox(height: 12),
          _buildDetailRow(
            context,
            'Jenis Bayar',
            transaction.isBeras ? '🌾 Beras' : '💵 Uang',
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(AppSizes.paddingMedium),
            decoration: BoxDecoration(
              color: isDark ? Colors.green.shade900.withOpacity(0.15) : Colors.green.shade50,
              borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
              border: Border.all(color: isDark ? Colors.green.shade800.withOpacity(0.3) : Colors.green.shade100),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Jumlah',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      transaction.formattedAmount,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.green.shade400 : Colors.green.shade700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Setara',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      transaction.equivalentAmount,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _buildDetailRow(context, 'Tanggal Bayar', transaction.paymentDateFormatted),
          if (transaction.notes != null && transaction.notes!.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildDetailRow(context, 'Keterangan', transaction.notes!),
          ],
        ],
      ),
    );
  }

  Widget _buildPetugasCard(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingLarge),
      decoration: BoxDecoration(
        color: theme.cardTheme.color ?? Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark ? Colors.purple.shade900.withOpacity(0.2) : Colors.purple.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.admin_panel_settings, color: isDark ? Colors.purple.shade300 : Colors.purple.shade700),
              ),
              const SizedBox(width: 12),
              Text('PETUGAS', style: AppTextStyles.heading3.copyWith(color: theme.colorScheme.onSurface)),
            ],
          ),
          const Divider(height: 24),
          _buildDetailRow(context, 'Dicatat oleh', transaction.recordedBy.name),
          const SizedBox(height: 12),
          _buildDetailRow(context, 'Role', transaction.recordedBy.role.toUpperCase()),
          const SizedBox(height: 12),
          _buildDetailRow(context, 'Waktu Input', transaction.createdAtFormatted),
        ],
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Text(': ', style: AppTextStyles.bodyMedium.copyWith(color: theme.colorScheme.onSurface)),
        Expanded(
          child: Text(
            value,
            style: AppTextStyles.bodyMedium.copyWith(color: theme.colorScheme.onSurface),
          ),
        ),
      ],
    );
  }
}
