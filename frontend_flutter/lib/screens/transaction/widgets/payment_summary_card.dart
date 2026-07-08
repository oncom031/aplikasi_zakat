import 'package:flutter/material.dart';
import '../../../utils/constants.dart';
import '../../../utils/formatters.dart';
import '../../../widgets/custom_button.dart';

class PaymentSummaryCard extends StatelessWidget {
  final double zakatAmount;
  final double infaqAmount;
  final double totalAmount;
  final String? riceTypeName;
  final VoidCallback onSubmit;
  final bool isLoading;
  final bool isRice;
  final double amountRice;

  const PaymentSummaryCard({
    super.key,
    required this.zakatAmount,
    required this.infaqAmount,
    required this.totalAmount,
    this.riceTypeName,
    required this.onSubmit,
    this.isLoading = false,
    this.isRice = false,
    this.amountRice = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(Theme.of(context).brightness == Brightness.dark ? 0.3 : 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Rincian Pembayaran',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (riceTypeName != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        riceTypeName!,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Zakat amount
              isRice
                  ? _buildRowText('Zakat Fitrah', '${Formatters.decimal(amountRice, decimals: 1)} kg')
                  : _buildRow('Zakat Fitrah', zakatAmount),
              
              // Infaq amount (if any)
              if (infaqAmount > 0) ...[
                const SizedBox(height: 8),
                _buildRow('Infaq/Shadaqah', infaqAmount),
              ],
              
              const SizedBox(height: 8),
              const Divider(height: 1),
              const SizedBox(height: 8),
              
              // Total
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Pembayaran',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    isRice
                        ? '${Formatters.decimal(amountRice, decimals: 1)} kg'
                        : Formatters.currency(totalAmount),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Submit button
              CustomButton(
                text: 'Simpan Transaksi',
                onPressed: isLoading ? () {} : onSubmit,
                icon: Icons.check_circle,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, double amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
          ),
        ),
        Text(
          Formatters.currency(amount),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildRowText(String label, String valueText) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
          ),
        ),
        Text(
          valueText,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
