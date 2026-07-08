import 'package:flutter/material.dart';
import '../../models/dashboard_stats.dart';
import '../../services/api_service.dart';
import '../../services/dashboard_service.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../transaction/add_transaction_screen.dart';
import '../mustahik/mustahik_list_screen.dart';
import '../distribution/distribution_history_screen.dart';
import '../../widgets/zakat_background.dart';
import '../report/annual_report_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  DashboardStats? _stats;
  bool _isLoading = true;
  String? _errorMessage;
  String? _userName;
  String? _avatarUrl;
  String _selectedPeriod = 'month'; // 'today' or 'month'

  void refreshData() {
    _loadDashboard();
    _loadUser();
  }

  @override
  void initState() {
    super.initState();
    _loadDashboard();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final userData = await ApiService.getUserData();
    if (userData != null && mounted) {
      setState(() {
        _userName = userData['name'] as String?;
        _avatarUrl = userData['avatar_url'] as String?;
      });
    }
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await DashboardService.getDashboard();
      
      if (result['success'] == true) {
        setState(() {
          _stats = result['data'];
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = result['message'] ?? 'Gagal memuat data';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Terjadi kesalahan: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ZakatBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? _buildErrorView()
                : _buildDashboardContent(),
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: AppColors.error),
            const SizedBox(height: AppSizes.paddingMedium),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyLarge,
            ),
            const SizedBox(height: AppSizes.paddingLarge),
            ElevatedButton.icon(
              onPressed: _loadDashboard,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardContent() {
    if (_stats == null) return const SizedBox.shrink();

    return RefreshIndicator(
      onRefresh: () async {
        await _loadDashboard();
        await _loadUser();
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
            // Premium Header with Profile Greeting & Gradient Banner
            SliverToBoxAdapter(child: _buildHeaderBanner()),

            // Main Content
            SliverPadding(
              padding: const EdgeInsets.all(AppSizes.paddingMedium),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Period Selector
                  _buildPeriodSelector(),
                  const SizedBox(height: AppSizes.paddingMedium),

                  // Statistics Section
                  _buildStatsSection(),
                  const SizedBox(height: AppSizes.paddingLarge),

                  // Quick Actions Menu
                  Text('Aksi Cepat', style: AppTextStyles.heading3.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: AppSizes.paddingSmall),
                  _buildQuickActionsGrid(),
                  const SizedBox(height: AppSizes.paddingLarge),

                  // Quick Info Info card
                  _buildQuickInfoCard(),
                  const SizedBox(height: AppSizes.paddingLarge),
                ]),
              ),
            ),
          ],
        ),
      );
  }

  Widget _buildHeaderBanner() {
    final quickInfo = _stats!.quickInfo;
    final now = DateTime.now();
    final days = ['Minggu','Senin','Selasa','Rabu','Kamis','Jumat','Sabtu'];
    final months = ['Januari','Februari','Maret','April','Mei','Juni','Juli','Agustus','September','Oktober','November','Desember'];
    final dateStr = '${days[now.weekday % 7]}, ${now.day} ${months[now.month - 1]} ${now.year}';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ClipPath(
      clipper: CurvedHeaderClipper(),
      child: Container(
        padding: const EdgeInsets.only(bottom: 40),
        decoration: const BoxDecoration(
          color: Color(0xFF1B5E20),
          image: DecorationImage(
            image: AssetImage('assets/images/green_header_pattern.png'),
            fit: BoxFit.cover,
            opacity: 0.15,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Assalamualaikum,',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _userName ?? 'Petugas Zakat',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Pembaruan: $dateStr',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.55),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.8),
                            width: 2.0,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 24,
                          backgroundColor: Colors.white24,
                          backgroundImage: _avatarUrl != null && _avatarUrl!.isNotEmpty
                              ? NetworkImage(_avatarUrl!)
                              : null,
                          child: _avatarUrl == null || _avatarUrl!.isEmpty
                              ? const Icon(Icons.person, color: Colors.white, size: 24)
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Ringkasan Angka Langsung
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'TOTAL MUZAKKI',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.5),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              quickInfo.totalMuzakki.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        height: 32,
                        width: 1,
                        color: Colors.white24,
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'TOTAL TRANSAKSI',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.5),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                quickInfo.totalAllTransactions.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }



  Widget _buildPeriodSelector() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade900 : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildPeriodButton('month', 'Bulan Ini'),
          ),
          Expanded(
            child: _buildPeriodButton('today', 'Hari Ini'),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodButton(String period, String label) {
    final isSelected = _selectedPeriod == period;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPeriod = period;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? Colors.grey.shade800 : Colors.white)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : (isDark ? Colors.grey.shade400 : Colors.grey.shade700),
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildStatsSection() {
    final double totalMoney = _selectedPeriod == 'today' 
        ? _stats!.today.totalMoney 
        : _stats!.month.totalMoney;
    final double totalRice = _selectedPeriod == 'today' 
        ? _stats!.today.totalRice 
        : _stats!.month.totalRice;
    final int totalTransactions = _selectedPeriod == 'today' 
        ? _stats!.today.totalTransactions 
        : _stats!.month.totalTransactions;
    final int totalPeople = _selectedPeriod == 'today' 
        ? _stats!.today.totalPeople 
        : _stats!.month.totalMuzakki;

    final periodLabel = _selectedPeriod == 'today' ? 'Hari Ini' : 'Bulan Ini';

    final theme = Theme.of(context);

    return Column(
      children: [
        _buildSolidStatCard(
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: theme.colorScheme.onPrimary,
          icon: Icons.monetization_on,
          title: 'Total Zakat Uang',
          subtitle: periodLabel,
          value: Formatters.currency(totalMoney),
        ),
        const SizedBox(height: AppSizes.paddingSmall),
        _buildSolidStatCard(
          backgroundColor: theme.colorScheme.secondary,
          foregroundColor: theme.colorScheme.onSecondary,
          icon: Icons.grain,
          title: 'Total Zakat Beras',
          subtitle: periodLabel,
          value: '${Formatters.decimal(totalRice, decimals: 1)} kg',
        ),
        const SizedBox(height: AppSizes.paddingSmall),
        Row(
          children: [
            Expanded(
              child: _buildCompactStatCard(
                backgroundColor: theme.colorScheme.primaryContainer,
                foregroundColor: theme.colorScheme.onPrimaryContainer,
                icon: Icons.assignment_outlined,
                title: 'Transaksi',
                value: totalTransactions.toString(),
              ),
            ),
            const SizedBox(width: AppSizes.paddingSmall),
            Expanded(
              child: _buildCompactStatCard(
                backgroundColor: theme.colorScheme.secondaryContainer,
                foregroundColor: theme.colorScheme.onSecondaryContainer,
                icon: Icons.family_restroom,
                title: 'Total Jiwa',
                value: totalPeople.toString(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Kartu statistik utama — warna solid tunggal, layout horizontal
  Widget _buildSolidStatCard({
    required Color backgroundColor,
    required Color foregroundColor,
    required IconData icon,
    required String title,
    required String subtitle,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: backgroundColor.withOpacity(0.15),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: foregroundColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: foregroundColor, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: foregroundColor.withOpacity(0.7),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    color: foregroundColor,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: foregroundColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              subtitle,
              style: TextStyle(
                color: foregroundColor,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Kartu statistik kecil berpasangan — warna solid, layout vertikal
  Widget _buildCompactStatCard({
    required Color backgroundColor,
    required Color foregroundColor,
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: backgroundColor.withOpacity(0.15),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: foregroundColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: foregroundColor, size: 18),
              ),
              Text(
                title,
                style: TextStyle(
                  color: foregroundColor.withOpacity(0.7),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            value,
            style: TextStyle(
              color: foregroundColor,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 2.15,
      children: [
        _buildActionCard(
          icon: Icons.add_moderator,
          label: 'Bayar Zakat',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddTransactionScreen()),
            );
          },
        ),
        _buildActionCard(
          icon: Icons.assessment_outlined,
          label: 'Laporan Fitrah',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AnnualReportScreen()),
            );
          },
        ),
        _buildActionCard(
          icon: Icons.people_outline,
          label: 'Kelola Mustahik',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const MustahikListScreen()),
            );
          },
        ),
        _buildActionCard(
          icon: Icons.volunteer_activism_outlined,
          label: 'Penyaluran Zakat',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const DistributionHistoryScreen()),
            );
          },
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final Color accentColor = Theme.of(context).colorScheme.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color ?? Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: accentColor, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(Icons.chevron_right, color: accentColor.withOpacity(0.35), size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickInfoCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.transparent : Colors.grey.shade100,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF2E7D32).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.info_outline, color: Color(0xFF2E7D32), size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Abdun Rosyid Chaidir',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Aplikasi ini dibuat sebagai penelitian PENGEMBANGAN SISTEM INFORMASI PENGELOLAAN ZAKAT BERBASIS MOBILE MENGGUNAKAN FLUTTER DAN LARAVEL REST API',
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CurvedHeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 35);
    
    // Wave curve: melengkung halus seperti di referensi
    path.quadraticBezierTo(
      size.width / 2,
      size.height,
      size.width,
      size.height - 35,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}



