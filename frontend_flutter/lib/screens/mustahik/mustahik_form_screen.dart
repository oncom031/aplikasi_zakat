import 'package:flutter/material.dart';
import '../../models/mustahik.dart';
import '../../services/mustahik_service.dart';
import '../../utils/constants.dart';
import '../../widgets/loading_overlay.dart';

class MustahikFormScreen extends StatefulWidget {
  final Mustahik? mustahik;
  final int defaultYear;

  const MustahikFormScreen({
    super.key,
    this.mustahik,
    required this.defaultYear,
  });

  @override
  State<MustahikFormScreen> createState() => _MustahikFormScreenState();
}

class _MustahikFormScreenState extends State<MustahikFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final _nameController = TextEditingController();
  final _nikController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();
  
  late int _selectedYear;
  String _selectedAsnaf = 'fakir';
  String _selectedStatus = 'layak';
  bool _isSaving = false;

  bool get _isEditMode => widget.mustahik != null;

  final List<int> _yearOptions = List.generate(10, (index) => DateTime.now().year - 5 + index);
  
  final List<Map<String, String>> _asnafOptions = [
    {'value': 'fakir', 'label': 'Fakir'},
    {'value': 'miskin', 'label': 'Miskin'},
    {'value': 'amil', 'label': 'Amil'},
    {'value': 'muallaf', 'label': 'Mu\'allaf'},
    {'value': 'riqab', 'label': 'Riqab'},
    {'value': 'gharim', 'label': 'Gharim'},
    {'value': 'fisabilillah', 'label': 'Fisabilillah'},
    {'value': 'ibnu_sabil', 'label': 'Ibnu Sabil'},
  ];

  final List<Map<String, String>> _statusOptions = [
    {'value': 'layak', 'label': 'Layak'},
    {'value': 'tidak_layak', 'label': 'Tidak Layak'},
    {'value': 'sudah_menerima', 'label': 'Sudah Menerima'},
  ];

  @override
  void initState() {
    super.initState();
    _selectedYear = widget.defaultYear;
    
    if (_isEditMode) {
      final m = widget.mustahik!;
      _nameController.text = m.name;
      _nikController.text = m.nik ?? '';
      _phoneController.text = m.phone ?? '';
      _addressController.text = m.address ?? '';
      _notesController.text = m.notes ?? '';
      _selectedAsnaf = m.asnafCategory ?? 'fakir';
      _selectedStatus = m.status ?? 'layak';
      if (m.year != null) {
        _selectedYear = m.year!;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nikController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final data = {
      'name': _nameController.text.trim(),
      'nik': _nikController.text.trim().isEmpty ? null : _nikController.text.trim(),
      'phone': _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
      'address': _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
      'year': _selectedYear,
      'asnaf_category': _selectedAsnaf,
      'status': _selectedStatus,
      'notes': _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
    };

    setState(() => _isSaving = true);
 
    try {
      final Map<String, dynamic> result;
      if (_isEditMode) {
        result = await MustahikService.updateMustahik(widget.mustahik!.id, data);
      } else {
        result = await MustahikService.createMustahik(data);
      }
 
      if (!mounted) return;
      setState(() => _isSaving = false);

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Data berhasil disimpan'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true); // Return true to trigger reload on previous page
      } else {
        String errMsg = result['message'] ?? 'Gagal menyimpan data';
        if (result['errors'] != null) {
          // If validator errors are provided, list them
          final errors = result['errors'] as Map<String, dynamic>;
          errMsg = errors.values.map((e) => (e as List).first).join('\n');
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errMsg),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      isLoading: _isSaving,
      child: Scaffold(
        backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Mustahik' : 'Tambah Mustahik'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.paddingMedium),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Profile Section Header
              const Text('Data Profil Personal', style: AppTextStyles.heading3),
              const SizedBox(height: AppSizes.paddingSmall),
              
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.paddingMedium),
                  child: Column(
                    children: [
                      // Name
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Nama Lengkap *',
                          prefixIcon: Icon(Icons.person),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nama lengkap wajib diisi';
                          }
                          if (value.trim().length < 3) {
                            return 'Nama lengkap minimal 3 karakter';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSizes.paddingMedium),

                      // NIK
                      TextFormField(
                        controller: _nikController,
                        decoration: const InputDecoration(
                          labelText: 'NIK (Nomor Induk Kependudukan)',
                          prefixIcon: Icon(Icons.badge),
                          border: OutlineInputBorder(),
                          helperText: 'Opsional, 16 digit angka',
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value != null && value.trim().isNotEmpty) {
                            if (value.trim().length != 16) {
                              return 'NIK harus terdiri dari 16 digit';
                            }
                            if (!RegExp(r'^[0-9]+$').hasMatch(value.trim())) {
                              return 'NIK harus berupa angka saja';
                            }
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSizes.paddingMedium),

                      // Phone
                      TextFormField(
                        controller: _phoneController,
                        decoration: const InputDecoration(
                          labelText: 'Nomor HP',
                          prefixIcon: Icon(Icons.phone),
                          border: OutlineInputBorder(),
                          helperText: 'Opsional, contoh: 081234567890',
                        ),
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value != null && value.trim().isNotEmpty) {
                            if (value.trim().length < 10 || value.trim().length > 15) {
                              return 'Nomor HP tidak valid (10-15 digit)';
                            }
                            if (!RegExp(r'^[0-9]+$').hasMatch(value.trim())) {
                              return 'Nomor HP harus berupa angka saja';
                            }
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSizes.paddingMedium),

                      // Address
                      TextFormField(
                        controller: _addressController,
                        decoration: const InputDecoration(
                          labelText: 'Alamat Lengkap',
                          prefixIcon: Icon(Icons.location_on),
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.paddingLarge),

              // Yearly Eligibility Section Header
              const Text('Kelayakan & Kategori Tahunan', style: AppTextStyles.heading3),
              const SizedBox(height: AppSizes.paddingSmall),

              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.paddingMedium),
                  child: Column(
                    children: [
                      // Year Selection
                      DropdownButtonFormField<int>(
                        value: _selectedYear,
                        decoration: const InputDecoration(
                          labelText: 'Tahun Kelayakan *',
                          prefixIcon: Icon(Icons.calendar_today),
                          border: OutlineInputBorder(),
                        ),
                        items: _yearOptions.map((year) {
                          return DropdownMenuItem<int>(
                            value: year,
                            child: Text(year.toString()),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _selectedYear = val;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: AppSizes.paddingMedium),

                      // Asnaf Category Selection
                      DropdownButtonFormField<String>(
                        value: _selectedAsnaf,
                        decoration: const InputDecoration(
                          labelText: 'Kategori Asnaf *',
                          prefixIcon: Icon(Icons.category),
                          border: OutlineInputBorder(),
                        ),
                        items: _asnafOptions.map((opt) {
                          return DropdownMenuItem<String>(
                            value: opt['value'],
                            child: Text(opt['label']!),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _selectedAsnaf = val;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: AppSizes.paddingMedium),

                      // Status Selection
                      DropdownButtonFormField<String>(
                        value: _selectedStatus,
                        decoration: const InputDecoration(
                          labelText: 'Status Kelayakan *',
                          prefixIcon: Icon(Icons.info),
                          border: OutlineInputBorder(),
                        ),
                        items: _statusOptions.map((opt) {
                          return DropdownMenuItem<String>(
                            value: opt['value'],
                            child: Text(opt['label']!),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _selectedStatus = val;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: AppSizes.paddingMedium),

                      // Notes
                      TextFormField(
                        controller: _notesController,
                        decoration: const InputDecoration(
                          labelText: 'Catatan Khusus',
                          prefixIcon: Icon(Icons.edit_note),
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.paddingLarge),

              // Submit Button
              ElevatedButton(
                onPressed: _handleSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  _isEditMode ? 'Simpan Perubahan' : 'Simpan Mustahik',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: AppSizes.paddingLarge),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
