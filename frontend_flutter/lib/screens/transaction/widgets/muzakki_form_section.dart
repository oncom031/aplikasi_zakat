import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../utils/constants.dart';
import '../../../utils/validators.dart';
import '../../../widgets/custom_text_field.dart';

class MuzakkiFormSection extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController nikController;
  final TextEditingController phoneController;
  final TextEditingController addressController;

  const MuzakkiFormSection({
    super.key,
    required this.nameController,
    required this.nikController,
    required this.phoneController,
    required this.addressController,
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
        children: [
          CustomTextField(
            label: 'Nama Lengkap *',
            hint: 'Masukkan nama lengkap',
            controller: nameController,
            validator: Validators.name,
            keyboardType: TextInputType.name,
          ),
          const SizedBox(height: AppSizes.paddingMedium),
          CustomTextField(
            label: 'NIK (Opsional)',
            hint: '16 digit NIK',
            controller: nikController,
            validator: Validators.nik,
            keyboardType: TextInputType.number,
            maxLength: 16,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: AppSizes.paddingMedium),
          CustomTextField(
            label: 'No. HP (Opsional)',
            hint: '08xxxxxxxxxx',
            controller: phoneController,
            validator: Validators.phone,
            keyboardType: TextInputType.phone,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: AppSizes.paddingMedium),
          CustomTextField(
            label: 'Alamat (Opsional)',
            hint: 'Masukkan alamat lengkap',
            controller: addressController,
            validator: Validators.address,
            keyboardType: TextInputType.multiline,
            maxLines: 3,
          ),
        ],
      ),
    );
  }
}
