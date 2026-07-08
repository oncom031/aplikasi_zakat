import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/rice_type.dart';
import '../../services/rice_type_service.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/loading_overlay.dart';
import '../../widgets/zakat_background.dart';

class RiceTypesScreen extends StatefulWidget {
  const RiceTypesScreen({super.key});

  @override
  State<RiceTypesScreen> createState() => _RiceTypesScreenState();
}

class _RiceTypesScreenState extends State<RiceTypesScreen> {
  List<RiceType> _riceTypes = [];
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadRiceTypes();
  }

  Future<void> _loadRiceTypes() async {
    setState(() => _isLoading = true);

    final result = await RiceTypeService.getAllRiceTypes();

    setState(() => _isLoading = false);

    if (result['success'] == true) {
      setState(() => _riceTypes = result['data']);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Gagal memuat data')),
        );
      }
    }
  }

  Future<void> _showAddEditDialog({RiceType? riceType}) async {
    final nameController = TextEditingController(text: riceType?.name ?? '');
    final priceController = TextEditingController(
      text: riceType != null ? riceType.pricePerKg.toStringAsFixed(0) : '',
    );
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(riceType == null ? 'Tambah Jenis Beras' : 'Edit Jenis Beras'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomTextField(
                  label: 'Nama Jenis Beras',
                  hint: 'Contoh: Beras Premium',
                  controller: nameController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Nama wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Harga per Kg (Rp)',
                  hint: 'Contoh: 15000',
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Harga wajib diisi';
                    }
                    final price = int.tryParse(value);
                    if (price == null || price < 1000) {
                      return 'Harga minimal Rp 1,000';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(context);
                  await _saveRiceType(
                    id: riceType?.id,
                    name: nameController.text.trim(),
                    price: double.parse(priceController.text),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _saveRiceType({
    int? id,
    required String name,
    required double price,
  }) async {
    setState(() => _isSaving = true);

    final data = {
      'name': name,
      'price_per_kg': price,
    };

    final result = id == null
        ? await RiceTypeService.createRiceType(data)
        : await RiceTypeService.updateRiceType(id, data);

    setState(() => _isSaving = false);

    if (result['success'] == true) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Berhasil disimpan'),
            backgroundColor: AppColors.success,
          ),
        );
      }
      _loadRiceTypes();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Gagal menyimpan'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _toggleActive(RiceType riceType) async {
    setState(() => _isSaving = true);

    final result = await RiceTypeService.toggleActive(riceType.id);

    setState(() => _isSaving = false);

    if (result['success'] == true) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Status berhasil diubah'),
            backgroundColor: AppColors.success,
          ),
        );
      }
      _loadRiceTypes();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Gagal mengubah status'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _deleteRiceType(RiceType riceType) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content: Text('Yakin ingin menghapus "${riceType.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      setState(() => _isSaving = true);

      final result = await RiceTypeService.deleteRiceType(riceType.id);

      setState(() => _isSaving = false);

      if (result['success'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Berhasil dihapus'),
              backgroundColor: AppColors.success,
            ),
          );
        }
        _loadRiceTypes();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Gagal menghapus'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      isLoading: _isSaving,
      child: ZakatBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: const Text('Kelola Jenis Beras'),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          body: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _loadRiceTypes,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(AppSizes.paddingMedium),
                    itemCount: _riceTypes.length + 1,
                    itemBuilder: (context, index) {
                      if (index == _riceTypes.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: CustomButton(
                            text: 'Tambah Jenis Beras',
                            icon: Icons.add,
                            onPressed: () => _showAddEditDialog(),
                          ),
                        );
                      }

                      final riceType = _riceTypes[index];
                      return _buildRiceTypeCard(riceType);
                    },
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildRiceTypeCard(RiceType riceType) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              riceType.name,
                              style: AppTextStyles.heading3.copyWith(
                                fontSize: 16,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: riceType.isActive
                                  ? theme.colorScheme.primaryContainer
                                  : theme.colorScheme.surfaceVariant,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              riceType.isActive ? 'Aktif' : 'Nonaktif',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: riceType.isActive
                                    ? theme.colorScheme.onPrimaryContainer
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        riceType.formattedPrice + '/kg',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showAddEditDialog(riceType: riceType),
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Edit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blue,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _toggleActive(riceType),
                    icon: Icon(
                      riceType.isActive ? Icons.visibility_off : Icons.visibility,
                      size: 16,
                    ),
                    label: Text(riceType.isActive ? 'Nonaktifkan' : 'Aktifkan'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: riceType.isActive ? Colors.orange : Colors.green,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => _deleteRiceType(riceType),
                  icon: const Icon(Icons.delete),
                  color: AppColors.error,
                  tooltip: 'Hapus',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
