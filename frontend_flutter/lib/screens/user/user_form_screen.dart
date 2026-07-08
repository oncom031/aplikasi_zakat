import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/user_service.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/zakat_background.dart';

class UserFormScreen extends StatefulWidget {
  final UserModel? user;

  const UserFormScreen({super.key, this.user});

  @override
  State<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  
  String _selectedRole = 'user';
  bool _isActive = true;
  bool _isLoading = false;

  bool get _isEdit => widget.user != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final user = widget.user!;
      _nameController.text = user.name;
      _emailController.text = user.email;
      _phoneController.text = user.phone ?? '';
      _selectedRole = user.role;
      _isActive = user.isActive;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final data = <String, dynamic>{
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
        'role': _selectedRole,
        'is_active': _isActive,
      };

      if (_passwordController.text.isNotEmpty) {
        data['password'] = _passwordController.text;
      }

      Map<String, dynamic> result;
      if (_isEdit) {
        result = await UserService.updateUser(widget.user!.id, data);
      } else {
        // Password is required for new users
        if (_passwordController.text.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Password wajib diisi untuk user baru'),
              backgroundColor: AppColors.error,
            ),
          );
          setState(() => _isLoading = false);
          return;
        }
        result = await UserService.createUser(data);
      }

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEdit ? 'Data user berhasil diupdate' : 'User baru berhasil ditambahkan'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Gagal menyimpan data user'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Kesalahan: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ZakatBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(_isEdit ? 'Edit User' : 'Tambah User Baru'),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.paddingMedium),
                child: Form(
                  key: _formKey,
                  child: Container(
                    padding: const EdgeInsets.all(AppSizes.paddingMedium),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color ?? Colors.white,
                      borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        Text(
                          _isEdit ? 'Ubah Informasi User' : 'Informasi Akun Baru',
                          style: AppTextStyles.heading3,
                        ),
                        const SizedBox(height: AppSizes.paddingMedium),

                        // Name field
                        CustomTextField(
                          label: 'Nama Lengkap *',
                          hint: 'Masukkan nama lengkap',
                          controller: _nameController,
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Nama tidak boleh kosong';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSizes.paddingMedium),

                        // Email field
                        CustomTextField(
                          label: 'Alamat Email *',
                          hint: 'contoh@domain.com',
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Email tidak boleh kosong';
                            }
                            if (!val.contains('@') || !val.contains('.')) {
                              return 'Format email tidak valid';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSizes.paddingMedium),

                        // Password field
                        CustomTextField(
                          label: _isEdit ? 'Ubah Password (Opsional)' : 'Password *',
                          hint: _isEdit ? 'Kosongkan jika tidak ingin diubah' : 'Minimal 6 karakter',
                          controller: _passwordController,
                          validator: (val) {
                            if (!_isEdit && (val == null || val.isEmpty)) {
                              return 'Password wajib diisi untuk user baru';
                            }
                            if (val != null && val.isNotEmpty && val.length < 6) {
                              return 'Password minimal 6 karakter';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSizes.paddingMedium),

                        // Phone field
                        CustomTextField(
                          label: 'Nomor Telepon',
                          hint: 'Contoh: 081234567890',
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: AppSizes.paddingMedium),

                        // Role Dropdown
                        const Text('Peran / Role *', style: AppTextStyles.bodyMedium),
                        const SizedBox(height: AppSizes.paddingSmall),
                        DropdownButtonFormField<String>(
                          value: _selectedRole,
                          decoration: InputDecoration(
                            border: const OutlineInputBorder(),
                            filled: true,
                            fillColor: Theme.of(context).brightness == Brightness.dark
                                ? Colors.grey.shade900
                                : Colors.white,
                          ),
                          items: const [
                            DropdownMenuItem(value: 'user', child: Text('Operator')),
                            DropdownMenuItem(value: 'admin', child: Text('Administrator')),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _selectedRole = val;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: AppSizes.paddingMedium),

                        // Status Active Switch
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Status Aktif', style: AppTextStyles.bodyMedium),
                                SizedBox(height: 2),
                                Text(
                                  'Izinkan user untuk masuk ke aplikasi',
                                  style: TextStyle(fontSize: 10, color: Colors.grey),
                                ),
                              ],
                            ),
                            Switch(
                              value: _isActive,
                              onChanged: (val) {
                                setState(() {
                                  _isActive = val;
                                });
                              },
                              activeColor: AppColors.primary,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.paddingLarge),

                        // Submit Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _submitForm,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              _isEdit ? 'Perbarui Data User' : 'Tambahkan User Baru',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
