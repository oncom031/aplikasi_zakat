import 'package:flutter/material.dart';
import '../../models/zakat_distribution.dart';
import '../../services/zakat_distribution_service.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/loading_overlay.dart';
import '../../widgets/zakat_background.dart';

class DistributionExecutionScreen extends StatefulWidget {
  final int year;

  const DistributionExecutionScreen({
    super.key,
    required this.year,
  });

  @override
  State<DistributionExecutionScreen> createState() => _DistributionExecutionScreenState();
}

class _DistributionExecutionScreenState extends State<DistributionExecutionScreen> {
  bool _isLoading = true;
  bool _isExecuting = false;
  String? _errorMessage;

  Map<String, dynamic>? _simulationData;
  List<ZakatDistribution> _mustahikDistributions = [];
  Map<String, dynamic> _asnafSummaries = {};

  @override
  void initState() {
    super.initState();
    _loadSimulation();
  }

  Future<void> _loadSimulation() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await ZakatDistributionService.getSimulation(widget.year);

      if (result['success'] == true) {
        final data = result['data'] as Map<String, dynamic>;
        final list = (data['mustahik_distributions'] as List)
            .map((item) => ZakatDistribution.fromJson(item))
            .toList();

        setState(() {
          _simulationData = data;
          _mustahikDistributions = list;
          _asnafSummaries = data['asnaf_summaries'] as Map<String, dynamic>;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = result['message'] ?? 'Gagal memuat simulasi';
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

  Future<void> _handleExecuteDistribution() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Konfirmasi Penyaluran Zakat ${widget.year}'),
        content: Text(
          'Apakah Anda yakin ingin membagikan zakat untuk tahun ${widget.year} secara massal kepada ${_mustahikDistributions.length} mustahik? \n\nTindakan ini akan membuat riwayat distribusi dan tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Salurkan Sekarang'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      if (!mounted) return;
      setState(() => _isExecuting = true);

      try {
        final result = await ZakatDistributionService.executeDistribution(widget.year);

        setState(() => _isExecuting = false);

        if (result['success'] == true) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Berhasil mendistribusikan zakat'),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context, true); // Pop back and return success to parent
        } else {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Gagal mendistribusikan zakat'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        setState(() => _isExecuting = false);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Terjadi kesalahan: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Color _getAsnafColor(ColorScheme scheme, String? asnaf) {
    switch (asnaf?.toLowerCase()) {
      case 'fakir':
        return scheme.error;
      case 'miskin':
        return scheme.tertiary;
      case 'amil':
        return scheme.primary;
      case 'muallaf':
        return scheme.secondary;
      case 'riqab':
        return scheme.outline;
      case 'gharim':
        return scheme.primary.withOpacity(0.7);
      case 'fisabilillah':
        return scheme.secondary.withOpacity(0.8);
      case 'ibnu_sabil':
        return scheme.tertiary.withOpacity(0.8);
      default:
        return scheme.outline;
    }
  }

  String _getAsnafText(String? asnaf) {
    switch (asnaf?.toLowerCase()) {
      case 'fakir':
        return 'Fakir';
      case 'miskin':
        return 'Miskin';
      case 'amil':
        return 'Amil';
      case 'muallaf':
        return 'Mu\'allaf';
      case 'riqab':
        return 'Riqab';
      case 'gharim':
        return 'Gharim';
      case 'fisabilillah':
        return 'Fisabilillah';
      case 'ibnu_sabil':
        return 'Ibnu Sabil';
      default:
        return asnaf ?? '-';
    }
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      isLoading: _isExecuting,
      child: ZakatBackground(
        child: DefaultTabController(
          length: 2,
          child: Scaffold(
            backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text('Simulasi Penyaluran (${widget.year})'),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            bottom: const TabBar(
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              indicatorColor: Colors.white,
              tabs: [
                Tab(text: 'Daftar Mustahik'),
                Tab(text: 'Ringkasan Asnaf'),
              ],
            ),
          ),
          body: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _errorMessage != null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(_errorMessage!, style: AppTextStyles.bodyLarge),
                          const SizedBox(height: AppSizes.paddingMedium),
                          ElevatedButton(
                            onPressed: _loadSimulation,
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        // sticky collection stats
                        _buildCollectionHeader(),
                        
                        Expanded(
                          child: TabBarView(
                            children: [
                              _buildMustahikListTab(),
                              _buildAsnafSummaryTab(),
                            ],
                          ),
                        ),

                        // bottom buttons
                        _buildBottomActionButton(),
                      ],
                    ),
          ),
        ),
      ),
    );
  }

  Widget _buildCollectionHeader() {
    if (_simulationData == null) return const SizedBox.shrink();
    final totals = _simulationData!['totals'];

    return Container(
      color: Theme.of(context).cardTheme.color ?? Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingMedium, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Total Zakat Uang', style: TextStyle(fontSize: 10, color: Colors.grey)),
              const SizedBox(height: 2),
              Text(
                Formatters.currency(totals['money']),
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Theme.of(context).colorScheme.primary),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('Total Zakat Beras', style: TextStyle(fontSize: 10, color: Colors.grey)),
              const SizedBox(height: 2),
              Text(
                '${Formatters.decimal(totals['rice'], decimals: 1)} kg',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Theme.of(context).colorScheme.secondary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMustahikListTab() {
    if (_mustahikDistributions.isEmpty) {
      return const Center(child: Text('Tidak ada mustahik aktif pada tahun ini.', style: TextStyle(fontStyle: FontStyle.italic)));
    }

    final scheme = Theme.of(context).colorScheme;

    return ListView.builder(
      padding: const EdgeInsets.all(AppSizes.paddingSmall),
      itemCount: _mustahikDistributions.length,
      itemBuilder: (context, index) {
        final item = _mustahikDistributions[index];
        final asnafColor = _getAsnafColor(scheme, item.asnafCategory);

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item.mustahikName,
                        style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Row(
                      children: [
                        if (item.isCustom) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: Colors.blue.shade200),
                            ),
                            child: const Text(
                              'KUSTOM',
                              style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.blue),
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: asnafColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: asnafColor),
                          ),
                          child: Text(
                            _getAsnafText(item.asnafCategory).toUpperCase(),
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: asnafColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const Divider(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Uang: ${Formatters.currency(item.amountMoney)}',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.primary),
                    ),
                    Text(
                      'Beras: ${Formatters.decimal(item.amountRice, decimals: 1)} kg',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.secondary),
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

  Widget _buildAsnafSummaryTab() {
    final activeCategories = _asnafSummaries.keys.toList();

    return ListView.builder(
      padding: const EdgeInsets.all(AppSizes.paddingMedium),
      itemCount: activeCategories.length,
      itemBuilder: (context, index) {
        final category = activeCategories[index];
        final summary = _asnafSummaries[category] as Map<String, dynamic>;
        final double pMoney = (summary['percentage_money'] as num).toDouble();
        final double pRice = (summary['percentage_rice'] as num).toDouble();
        final int count = summary['total_mustahik'] as int;
        final allocated = summary['allocated'] as Map<String, dynamic>;
        final distributed = summary['distributed'] as Map<String, dynamic>;

        final scheme = Theme.of(context).colorScheme;
        final asnafColor = _getAsnafColor(scheme, category);

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _getAsnafText(category).toUpperCase(),
                      style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold, color: asnafColor),
                    ),
                    Text(
                      'Uang: ${pMoney.toStringAsFixed(0)}% | Beras: ${pRice.toStringAsFixed(0)}% | $count Jiwa',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
                    ),
                  ],
                ),
                const Divider(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Alokasi Uang', style: TextStyle(fontSize: 10, color: Colors.grey)),
                          const SizedBox(height: 2),
                          Text(Formatters.currency(allocated['money']), style: const TextStyle(fontSize: 11)),
                          const SizedBox(height: 4),
                          const Text('Tersalurkan Uang', style: TextStyle(fontSize: 10, color: Colors.grey)),
                          Text(Formatters.currency(distributed['money']), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: scheme.primary)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Alokasi Beras', style: TextStyle(fontSize: 10, color: Colors.grey)),
                          const SizedBox(height: 2),
                          Text('${Formatters.decimal(allocated['rice'], decimals: 1)} kg', style: const TextStyle(fontSize: 11)),
                          const SizedBox(height: 4),
                          const Text('Tersalurkan Beras', style: TextStyle(fontSize: 10, color: Colors.grey)),
                          Text('${Formatters.decimal(distributed['rice'], decimals: 1)} kg', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.orange)),
                        ],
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

  Widget _buildBottomActionButton() {
    if (_mustahikDistributions.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingMedium),
      color: Theme.of(context).cardTheme.color ?? Colors.white,
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                Navigator.pop(context); // Go back to settings to adjust percentages
              },
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Kembali & Sesuaikan'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: _handleExecuteDistribution,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Salurkan Zakat', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}
