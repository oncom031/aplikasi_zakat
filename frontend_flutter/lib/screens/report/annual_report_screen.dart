import 'package:flutter/material.dart';
import '../../services/report_service.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/zakat_background.dart';

class AnnualReportScreen extends StatefulWidget {
  const AnnualReportScreen({super.key});

  @override
  State<AnnualReportScreen> createState() => _AnnualReportScreenState();
}

class _AnnualReportScreenState extends State<AnnualReportScreen> {
  int _selectedYear = DateTime.now().year;
  Map<String, dynamic>? _reportData;
  bool _isLoading = true;
  String? _errorMessage;

  final List<int> _availableYears = List.generate(
    5,
    (index) => DateTime.now().year - index,
  );

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  Future<void> _loadReport() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await ReportService.getAnnualReport(_selectedYear);

      if (result['success'] == true) {
        setState(() {
          _reportData = result['data'];
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = result['message'] ?? 'Gagal memuat laporan';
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
        appBar: AppBar(
          title: const Text('Laporan Tahunan Zakat'),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? _buildErrorView()
                : _buildReportContent(),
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
              onPressed: _loadReport,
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

  Widget _buildReportContent() {
    if (_reportData == null) return const SizedBox.shrink();

    final summary = _reportData!['summary'];
    final monthly = _reportData!['monthly'] as List;
    final byPaymentType = _reportData!['by_payment_type'];
    final topStats = _reportData!['top_stats'];

    return RefreshIndicator(
      onRefresh: _loadReport,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
              // Premium Year Selector
              _buildYearSelector(),

              Padding(
                padding: const EdgeInsets.all(AppSizes.paddingMedium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Summary cards
                    Text('Ringkasan Tahun $_selectedYear', style: AppTextStyles.heading3.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: AppSizes.paddingSmall),
                    _buildSummaryCards(summary),

                    const SizedBox(height: AppSizes.paddingLarge),



                    // Payment type distribution
                    Text('Metode Pembayaran', style: AppTextStyles.heading3.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: AppSizes.paddingSmall),
                    _buildPaymentTypeCard(byPaymentType),

                    const SizedBox(height: AppSizes.paddingLarge),

                    // Monthly breakdown
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Rincian Bulanan', style: AppTextStyles.heading3.copyWith(fontWeight: FontWeight.bold)),
                        const Icon(Icons.calendar_month, color: Colors.grey, size: 20),
                      ],
                    ),
                    const SizedBox(height: AppSizes.paddingSmall),
                    _buildMonthlyList(monthly),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
  }

  Widget _buildYearSelector() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.primary, Color(0xFF0F5A47)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pilih Tahun Laporan',
            style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 38,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _availableYears.length,
              itemBuilder: (context, index) {
                final year = _availableYears[index];
                final isSelected = year == _selectedYear;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedYear = year;
                    });
                    _loadReport();
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.white : Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected ? Colors.white : Colors.white24,
                        width: 1,
                      ),
                    ),
                    child: Text(
                      year.toString(),
                      style: TextStyle(
                        color: isSelected ? AppColors.primary : Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(Map<String, dynamic> summary) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildGradientCard(
                gradientColors: [const Color(0xFF11998e), const Color(0xFF38ef7d)],
                icon: Icons.monetization_on,
                title: 'Total Zakat Uang',
                value: Formatters.currency(_toDouble(summary['total_money'])),
              ),
            ),
            const SizedBox(width: AppSizes.paddingSmall),
            Expanded(
              child: _buildGradientCard(
                gradientColors: [const Color(0xFFf12711), const Color(0xFFf5af19)],
                icon: Icons.grain,
                title: 'Total Zakat Beras',
                value: '${Formatters.decimal(_toDouble(summary['total_rice']), decimals: 1)} kg',
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.paddingSmall),
        Row(
          children: [
            Expanded(
              child: _buildCompactCard(
                icon: Icons.receipt_long_outlined,
                title: 'Transaksi',
                value: (summary['total_transactions'] ?? 0).toString(),
                color: Colors.blue.shade700,
              ),
            ),
            const SizedBox(width: AppSizes.paddingSmall),
            Expanded(
              child: _buildCompactCard(
                icon: Icons.people_outline,
                title: 'Total Muzakki',
                value: (summary['total_muzakki'] ?? 0).toString(),
                color: Colors.purple.shade700,
              ),
            ),
            const SizedBox(width: AppSizes.paddingSmall),
            Expanded(
              child: _buildCompactCard(
                icon: Icons.family_restroom,
                title: 'Jiwa Dibayar',
                value: (summary['total_people'] ?? 0).toString(),
                color: Colors.teal.shade700,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGradientCard({
    required List<Color> gradientColors,
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      height: 110,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: gradientColors[0].withOpacity(0.3),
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
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Icon(icon, color: Colors.white, size: 20),
            ],
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildCompactCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.transparent : Colors.grey.shade100,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: TextStyle(fontSize: 10, color: Theme.of(context).textTheme.bodySmall?.color),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentTypeCard(Map<String, dynamic> byPaymentType) {
    // Parse using the correct nested structure returned from ReportService
    final berasPercentage = _toDouble(byPaymentType['beras']?['percentage']);
    final uangPercentage = _toDouble(byPaymentType['uang']?['percentage']);
    final berasCount = byPaymentType['beras']?['count'] ?? 0;
    final uangCount = byPaymentType['uang']?['count'] ?? 0;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.transparent : Colors.grey.shade100,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Segmented Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Row(
              children: [
                if (berasPercentage > 0)
                  Expanded(
                    flex: (berasPercentage * 10).round(),
                    child: Container(
                      height: 12,
                      color: Colors.orange.shade400,
                    ),
                  ),
                if (uangPercentage > 0)
                  Expanded(
                    flex: (uangPercentage * 10).round(),
                    child: Container(
                      height: 12,
                      color: Colors.green.shade400,
                    ),
                  ),
                if (berasPercentage == 0 && uangPercentage == 0)
                  Expanded(
                    child: Container(
                      height: 12,
                      color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Legends
          Row(
            children: [
              _buildLegend(
                color: Colors.orange.shade400,
                label: 'Zakat Beras',
                count: berasCount,
                percentage: berasPercentage,
              ),
              const SizedBox(width: 16),
              _buildLegend(
                color: Colors.green.shade400,
                label: 'Zakat Uang',
                count: uangCount,
                percentage: uangPercentage,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegend({
    required Color color,
    required String label,
    required int count,
    required double percentage,
  }) {
    return Expanded(
      child: Row(
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
                ),
                Text(
                  '$count Transaksi (${percentage.toStringAsFixed(1)}%)',
                  style: TextStyle(fontSize: 10, color: Theme.of(context).textTheme.bodySmall?.color),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyList(List monthly) {
    // Filter months with actual transactions to keep it neat, or show all
    final activeMonthly = monthly.where((data) => (data['transactions'] ?? 0) > 0).toList();

    if (activeMonthly.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 40),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color ?? Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_open, color: Colors.grey.shade300, size: 48),
            const SizedBox(height: 10),
            const Text(
              'Belum ada transaksi di tahun ini',
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ],
        ),
      );
    }

    final months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: activeMonthly.length,
      itemBuilder: (context, index) {
        final data = activeMonthly[index];
        final monthIndex = (data['month'] ?? 1) - 1;

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: Theme.of(context).dividerColor),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      months[monthIndex],
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${data['transactions']} Transaksi',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(height: 1, color: Colors.black12),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildMonthlyMetric(
                        icon: Icons.people_outline,
                        iconColor: Colors.purple,
                        label: 'Muzakki',
                        value: '${data['muzakki'] ?? 0} Jiwa',
                      ),
                    ),
                    Expanded(
                      child: _buildMonthlyMetric(
                        icon: Icons.monetization_on_outlined,
                        iconColor: Colors.green,
                        label: 'Dana Zakat',
                        value: Formatters.compactNumber(_toDouble(data['total_money'])),
                      ),
                    ),
                    Expanded(
                      child: _buildMonthlyMetric(
                        icon: Icons.grain_outlined,
                        iconColor: Colors.orange,
                        label: 'Beras Zakat',
                        value: '${Formatters.decimal(_toDouble(data['total_rice']), decimals: 1)} kg',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMonthlyMetric({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: iconColor, size: 13),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(fontSize: 10, color: theme.textTheme.bodySmall?.color ?? Colors.grey),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}
