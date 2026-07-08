import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../models/zakat_type.dart';
import '../../../models/rice_type.dart';
import '../../../utils/constants.dart';
import '../../../utils/validators.dart';
import '../../../utils/currency_input_formatter.dart';
import '../../../widgets/custom_text_field.dart';

class ZakatFormSection extends StatelessWidget {
  final List<ZakatType> zakatTypes;
  final ZakatType? selectedZakatType;
  final Function(ZakatType?) onZakatTypeChanged;
  
  final List<RiceType> riceTypes;
  final RiceType? selectedRiceType;
  final Function(RiceType?) onRiceTypeChanged;
  
  final TextEditingController numberOfPeopleController;
  final String paymentType;
  final Function(String) onPaymentTypeChanged;
  
  final TextEditingController amountRiceController;
  final TextEditingController infaqController;
  
  final DateTime paymentDate;
  final VoidCallback onSelectDate;
  final String Function(DateTime) formatDate;
  
  final TextEditingController notesController;

  const ZakatFormSection({
    super.key,
    required this.zakatTypes,
    required this.selectedZakatType,
    required this.onZakatTypeChanged,
    required this.riceTypes,
    required this.selectedRiceType,
    required this.onRiceTypeChanged,
    required this.numberOfPeopleController,
    required this.paymentType,
    required this.onPaymentTypeChanged,
    required this.amountRiceController,
    required this.infaqController,
    required this.paymentDate,
    required this.onSelectDate,
    required this.formatDate,
    required this.notesController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingMedium),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Zakat Type Dropdown
          DropdownButtonFormField<ZakatType>(
            value: selectedZakatType,
            decoration: InputDecoration(
              labelText: 'Jenis Zakat *',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
              ),
              filled: true,
              fillColor: Theme.of(context).brightness == Brightness.dark ? Colors.grey.shade900 : Colors.white,
            ),
            items: zakatTypes.map((type) {
              return DropdownMenuItem(
                value: type,
                child: Text(type.name),
              );
            }).toList(),
            onChanged: onZakatTypeChanged,
            validator: (value) {
              if (value == null) return 'Pilih jenis zakat';
              return null;
            },
          ),
          
          const SizedBox(height: AppSizes.paddingMedium),
          
          // Rice Type Dropdown (for uang payment)
          if (paymentType == PaymentType.uang && riceTypes.isNotEmpty)
            Column(
              children: [
                DropdownButtonFormField<RiceType>(
                  value: selectedRiceType,
                  decoration: InputDecoration(
                    labelText: 'Jenis Beras (Patokan Harga) *',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).brightness == Brightness.dark ? Colors.grey.shade900 : Colors.white,
                    helperText: 'Pilih jenis beras untuk kalkulasi harga',
                    helperMaxLines: 2,
                  ),
                  items: riceTypes.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text('${type.name} - ${type.formattedPrice}/kg'),
                    );
                  }).toList(),
                  onChanged: onRiceTypeChanged,
                  validator: (value) {
                    if (paymentType == PaymentType.uang && value == null) {
                      return 'Pilih jenis beras';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSizes.paddingMedium),
              ],
            ),
          
          // Number of People
          CustomTextField(
            label: 'Jumlah Jiwa *',
            hint: 'Masukkan jumlah jiwa',
            controller: numberOfPeopleController,
            validator: Validators.numberOfPeople,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          
          const SizedBox(height: AppSizes.paddingMedium),
          
          // Payment Type Selector
          const Text('Jenis Bayar *', style: AppTextStyles.bodyLarge),
          const SizedBox(height: AppSizes.paddingSmall),
          Row(
            children: [
              Expanded(
                child: _PaymentTypeCard(
                  type: PaymentType.beras,
                  icon: Icons.grain,
                  label: 'Beras',
                  selected: paymentType == PaymentType.beras,
                  onTap: () => onPaymentTypeChanged(PaymentType.beras),
                ),
              ),
              const SizedBox(width: AppSizes.paddingSmall),
              Expanded(
                child: _PaymentTypeCard(
                  type: PaymentType.uang,
                  icon: Icons.attach_money,
                  label: 'Uang',
                  selected: paymentType == PaymentType.uang,
                  onTap: () => onPaymentTypeChanged(PaymentType.uang),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AppSizes.paddingMedium),
          
          // Amount fields
          if (paymentType == PaymentType.beras)
            CustomTextField(
              label: 'Jumlah Beras (kg) *',
              hint: 'Masukkan jumlah beras',
              controller: amountRiceController,
              validator: (value) => Validators.amountRice(value, isRequired: true),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
            )
          else
            Column(
              children: [
                CustomTextField(
                  label: 'Infaq/Shadaqah (Opsional)',
                  hint: '0',
                  controller: infaqController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [CurrencyInputFormatter()],
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(left: 16, top: 14),
                    child: Text(
                      'Rp',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.paddingSmall),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark ? Colors.blue.shade900.withOpacity(0.2) : Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Colors.blue.shade800 : Colors.blue.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, size: 16, color: Theme.of(context).brightness == Brightness.dark ? Colors.blue.shade300 : Colors.blue.shade700),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Rincian pembayaran akan ditampilkan di bawah',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).brightness == Brightness.dark ? Colors.blue.shade300 : Colors.blue.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          
          const SizedBox(height: AppSizes.paddingMedium),
          
          // Payment Date
          InkWell(
            onTap: onSelectDate,
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'Tanggal Bayar *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                ),
                filled: true,
                fillColor: Theme.of(context).brightness == Brightness.dark ? Colors.grey.shade900 : Colors.white,
                suffixIcon: const Icon(Icons.calendar_today),
              ),
              child: Text(
                formatDate(paymentDate),
                style: AppTextStyles.bodyLarge,
              ),
            ),
          ),
          
          const SizedBox(height: AppSizes.paddingMedium),
          
          // Notes
          CustomTextField(
            label: 'Keterangan (Opsional)',
            hint: 'Tambahan keterangan',
            controller: notesController,
            validator: Validators.notes,
            keyboardType: TextInputType.multiline,
            maxLines: 3,
            maxLength: 500,
          ),
        ],
      ),
    );
  }
}

class _PaymentTypeCard extends StatelessWidget {
  final String type;
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentTypeCard({
    required this.type,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.paddingMedium),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withOpacity(0.15)
              : (isDark ? Colors.grey.shade900 : Colors.grey.shade100),
          borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
          border: Border.all(
            color: selected
                ? AppColors.primary
                : (isDark ? Colors.grey.shade800 : Colors.grey.shade300),
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: selected
                  ? AppColors.primary
                  : (isDark ? Colors.grey.shade500 : Colors.grey),
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                color: selected
                    ? AppColors.primary
                    : (isDark ? Colors.grey.shade500 : Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
