import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/zakat_background.dart';
import '../../services/auth_service.dart';
import '../../services/settings_service.dart';
import '../../models/zakat_settings.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/loading_overlay.dart';
import '../login_screen.dart';
import 'rice_types_screen.dart';
import '../user/user_list_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _user;
  ZakatSettings? _settings;
  bool _isLoading = true;
  bool _isSavingSettings = false;
  
  final _fitrahRiceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _fitrahRiceController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);

    try {
      // Load user profile
      final profileResult = await AuthService.getProfile();
      if (profileResult['success'] == true) {
        setState(() => _user = profileResult['data']);
      }

      // Load settings if admin
      if (_user != null && _user!['role'] == UserRole.admin) {
        final settingsResult = await SettingsService.getSettings();
        if (settingsResult['success'] == true) {
          final settings = settingsResult['data'];
          setState(() {
            _settings = settings;
            _fitrahRiceController.text = settings.fitrahRicePerPerson.toString();
          });
        }
      }

      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _saveSettings() async {
    if (_fitrahRiceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mohon lengkapi field')),
      );
      return;
    }

    setState(() => _isSavingSettings = true);

    try {
      final data = {
        'fitrah_rice_per_person': double.parse(_fitrahRiceController.text),
      };

      final result = await SettingsService.updateSettings(data);

      setState(() => _isSavingSettings = false);

      if (result['success'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pengaturan berhasil disimpan'),
              backgroundColor: AppColors.success,
            ),
          );
          _loadProfile(); // Reload to get updated settings
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Gagal menyimpan pengaturan'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      setState(() => _isSavingSettings = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Konfirmasi Logout'),
          content: const Text('Apakah Anda yakin ingin keluar?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await AuthService.logout();
      
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      isLoading: _isSavingSettings,
      child: ZakatBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: const Text('Profil'),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadProfile,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppSizes.paddingMedium),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildProfileCard(),
                      const SizedBox(height: AppSizes.paddingMedium),

                      _buildThemeCard(),
                      const SizedBox(height: AppSizes.paddingMedium),
                      
                      // Settings section (admin only)
                      if (_user != null && _user!['role'] == UserRole.admin) ...[
                        _buildSettingsCard(),
                        const SizedBox(height: AppSizes.paddingMedium),
                        _buildRiceTypesCard(),
                        const SizedBox(height: AppSizes.paddingMedium),
                        _buildUserManagementCard(),
                        const SizedBox(height: AppSizes.paddingMedium),
                      ],
                      
                      _buildLogoutButton(),
                    ],
                  ),
                ),
              ),
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    final avatarUrl = _user?['avatar_url'] as String?;
    final userName = _user?['name'] ?? 'User';
    final initial = userName.isNotEmpty ? userName[0].toUpperCase() : 'U';

    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingLarge),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 46,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            backgroundImage: avatarUrl != null && avatarUrl.isNotEmpty
                ? NetworkImage(avatarUrl)
                : null,
            child: avatarUrl == null || avatarUrl.isEmpty
                ? Text(
                    initial,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  )
                : null,
          ),
          const SizedBox(height: AppSizes.paddingMedium),
          Text(
            userName,
            style: AppTextStyles.heading2,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSizes.paddingSmall),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.paddingSmall,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: _user?['role'] == UserRole.admin
                  ? Colors.red.shade50
                  : Colors.blue.shade50,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              (_user?['role'] ?? 'user').toUpperCase(),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: _user?['role'] == UserRole.admin
                    ? Colors.red.shade700
                    : Colors.blue.shade700,
              ),
            ),
          ),
          const SizedBox(height: AppSizes.paddingMedium),
          OutlinedButton.icon(
            onPressed: () async {
              final needRefresh = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const EditProfileScreen()),
              );
              if (needRefresh == true) {
                _loadProfile();
              }
            },
            icon: const Icon(Icons.edit, size: 16),
            label: const Text('Edit Profil'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          const Divider(height: 32),
          _buildInfoRow(Icons.email, _user?['email'] ?? '-'),
          const SizedBox(height: 12),
          _buildInfoRow(Icons.phone, _user?['phone'] ?? '-'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodyMedium,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsCard() {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingLarge),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Colors.white,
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
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.settings, color: Colors.orange.shade700),
              ),
              const SizedBox(width: 12),
              const Text('PENGATURAN ZAKAT', style: AppTextStyles.heading3),
            ],
          ),
          const Divider(height: 24),
          
          const Text(
            'Pengaturan ini akan mempengaruhi kalkulasi zakat untuk transaksi dengan pembayaran BERAS.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          
          const SizedBox(height: AppSizes.paddingMedium),
          
          CustomTextField(
            label: 'Zakat Fitrah per Jiwa (kg)',
            hint: 'Masukkan jumlah beras',
            controller: _fitrahRiceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
            ],
            validator: (value) {
              if (value == null || value.isEmpty) return 'Wajib diisi';
              final number = double.tryParse(value);
              if (number == null || number < 0.1) return 'Minimal 0.1 kg';
              return null;
            },
          ),
          
          const SizedBox(height: AppSizes.paddingSmall),
          
          const Text(
            '* Untuk pembayaran dengan UANG, harga menggunakan jenis beras yang dipilih muzakki.',
            style: TextStyle(fontSize: 11, color: AppColors.textSecondary, fontStyle: FontStyle.italic),
          ),
          
          const SizedBox(height: AppSizes.paddingLarge),
          
          CustomButton(
            text: 'Simpan Pengaturan',
            onPressed: _saveSettings,
            icon: Icons.save,
          ),
        ],
      ),
    );
  }

  Widget _buildRiceTypesCard() {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingLarge),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Colors.white,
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
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.grain, color: Colors.green.shade700),
              ),
              const SizedBox(width: 12),
              const Text('JENIS BERAS', style: AppTextStyles.heading3),
            ],
          ),
          const Divider(height: 24),
          
          const Text(
            'Kelola berbagai jenis beras dengan harga yang berbeda untuk kalkulasi zakat.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          
          const SizedBox(height: AppSizes.paddingMedium),
          
          CustomButton(
            text: 'Kelola Jenis Beras',
            icon: Icons.arrow_forward,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const RiceTypesScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildThemeCard() {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingLarge),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Colors.white,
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
                  color: themeProvider.isDarkMode ? Colors.blue.shade900.withOpacity(0.2) : Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode, 
                  color: themeProvider.isDarkMode ? Colors.blue.shade300 : Colors.amber.shade700
                ),
              ),
              const SizedBox(width: 12),
              const Text('TEMA APLIKASI', style: AppTextStyles.heading3),
            ],
          ),
          const Divider(height: 24),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    themeProvider.isDarkMode ? 'Mode Gelap Aktif' : 'Mode Terang Aktif',
                    style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Ubah tampilan warna visual aplikasi',
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                ],
              ),
              Switch(
                value: themeProvider.isDarkMode,
                activeColor: AppColors.primary,
                onChanged: (value) {
                  themeProvider.toggleTheme(value);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton() {
    return CustomButton(
      text: 'Logout',
      onPressed: _logout,
      backgroundColor: AppColors.error,
      icon: Icons.logout,
    );
  }

  Widget _buildUserManagementCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingLarge),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Colors.white,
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
                child: Icon(Icons.people_outline, color: isDark ? Colors.blue.shade300 : Colors.blue.shade700),
              ),
              const SizedBox(width: 12),
              const Text('MANAJEMEN USER', style: AppTextStyles.heading3),
            ],
          ),
          const Divider(height: 24),
          
          const Text(
            'Kelola akun administrator dan operator yang dapat mengakses sistem aplikasi.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          
          const SizedBox(height: AppSizes.paddingMedium),
          
          CustomButton(
            text: 'Kelola Akun User',
            icon: Icons.arrow_forward,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const UserListScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
