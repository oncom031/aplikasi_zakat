import 'package:flutter/material.dart';
import '../../models/zakat_distribution.dart';
import '../../services/api_service.dart';
import '../../services/zakat_distribution_service.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/zakat_background.dart';
import 'distribution_settings_screen.dart';

class DistributionHistoryScreen extends StatefulWidget {
  const DistributionHistoryScreen({super.key});

  @override
  State<DistributionHistoryScreen> createState() => _DistributionHistoryScreenState();
}

class _DistributionHistoryScreenState extends State<DistributionHistoryScreen> {
  List<ZakatDistribution> _history = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _errorMessage;
  
  // Year summary info
  Map<String, dynamic>? _summary;

  // Filters
  final _searchController = TextEditingController();
  int _selectedYear = DateTime.now().year;
  int _currentPage = 1;
  bool _hasMore = true;
  bool _isAdmin = false;

  final ScrollController _scrollController = ScrollController();

  final List<int> _yearOptions = List.generate(10, (index) => DateTime.now().year - 5 + index);

  @override
  void initState() {
    super.initState();
    _checkRole();
    _loadData();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoadingMore && _hasMore) {
        _loadMore();
      }
    }
  }

  Future<void> _checkRole() async {
    final userData = await ApiService.getUserData();
    if (userData != null && mounted) {
      setState(() {
        _isAdmin = userData['role'] == UserRole.admin;
      });
    }
  }

  Future<void> _loadData({bool isRefresh = false}) async {
    if (isRefresh) {
      setState(() {
        _currentPage = 1;
        _hasMore = true;
        _history.clear();
      });
    }

    setState(() {
      _isLoading = isRefresh || _currentPage == 1;
      _errorMessage = null;
    });

    try {
      // Fetch summary and history in parallel
      final results = await Future.wait([
        ZakatDistributionService.getSummary(_selectedYear),
        ZakatDistributionService.getHistory(
          page: _currentPage,
          year: _selectedYear,
          search: _searchController.text.isEmpty ? null : _searchController.text,
        ),
      ]);

      final summaryResult = results[0];
      final historyResult = results[1];

      if (summaryResult['success'] == true && historyResult['success'] == true) {
        final newHistory = historyResult['data'] as List<ZakatDistribution>;
        final meta = historyResult['meta'];

        setState(() {
          _summary = summaryResult['data'];
          if (_currentPage == 1) {
            _history = newHistory;
          } else {
            _history.addAll(newHistory);
          }
          _hasMore = meta['current_page'] < meta['last_page'];
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = summaryResult['message'] ?? historyResult['message'] ?? 'Gagal memuat data';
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

  Future<void> _loadMore() async {
    setState(() => _isLoadingMore = true);
    _currentPage++;
    try {
      final historyResult = await ZakatDistributionService.getHistory(
        page: _currentPage,
        year: _selectedYear,
        search: _searchController.text.isEmpty ? null : _searchController.text,
      );

      if (historyResult['success'] == true) {
        final newHistory = historyResult['data'] as List<ZakatDistribution>;
        final meta = historyResult['meta'];

        setState(() {
          _history.addAll(newHistory);
          _hasMore = meta['current_page'] < meta['last_page'];
        });
      }
    } catch (_) {}
    setState(() => _isLoadingMore = false);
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
    return ZakatBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Riwayat Penyaluran Zakat'),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
      body: Column(
        children: [
          // Filter Bar
          Container(
            padding: const EdgeInsets.all(AppSizes.paddingMedium),
            color: Theme.of(context).cardTheme.color ?? Colors.white,
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Cari nama mustahik...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                _loadData(isRefresh: true);
                              },
                            )
                          : null,
                      border: const OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(8)),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    onSubmitted: (value) => _loadData(isRefresh: true),
                  ),
                ),
                const SizedBox(width: AppSizes.paddingSmall),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<int>(
                    value: _selectedYear,
                    decoration: const InputDecoration(
                      labelText: 'Tahun',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(8)),
                      ),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                        _loadData(isRefresh: true);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          
          // Summary Cards
          if (_summary != null && !_isLoading) _buildSummarySection(),

          // History List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(_errorMessage!, style: AppTextStyles.bodyLarge),
                            const SizedBox(height: AppSizes.paddingMedium),
                            ElevatedButton(
                              onPressed: () => _loadData(isRefresh: true),
                              child: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      )
                    : _history.isEmpty
                        ? const EmptyState(
                            title: 'Tidak Ada Data Penyaluran',
                            message: 'Belum ada dana zakat yang dibagikan pada tahun ini.',
                            icon: Icons.assignment_ind_outlined,
                          )
                        : RefreshIndicator(
                            onRefresh: () => _loadData(isRefresh: true),
                            child: ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingSmall, vertical: 6),
                              itemCount: _history.length + (_isLoadingMore ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index == _history.length) {
                                  return const Padding(
                                    padding: EdgeInsets.all(AppSizes.paddingMedium),
                                    child: Center(child: CircularProgressIndicator()),
                                  );
                                }

                                 final item = _history[index];
                                 final scheme = Theme.of(context).colorScheme;
                                 final asnafColor = _getAsnafColor(scheme, item.asnafCategory);

                                return Card(
                                  margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                                  elevation: 1,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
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
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            if (item.nik != null)
                                              Text('NIK: ${item.nik}  |  ', style: AppTextStyles.bodySmall),
                                            Text(
                                              'Tgl: ${item.distributedAt}',
                                              style: AppTextStyles.bodySmall,
                                            ),
                                          ],
                                        ),
                                        const Divider(height: 16),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                const Text('Uang Diterima', style: TextStyle(fontSize: 10, color: Colors.grey)),
                                                const SizedBox(height: 2),
                                                Text(
                                                  Formatters.currency(item.amountMoney),
                                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.green),
                                                ),
                                              ],
                                            ),
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.end,
                                              children: [
                                                const Text('Beras Diterima', style: TextStyle(fontSize: 10, color: Colors.grey)),
                                                const SizedBox(height: 2),
                                                Text(
                                                  '${Formatters.decimal(item.amountRice, decimals: 1)} kg',
                                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.orange),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
      floatingActionButton: _isAdmin && _summary != null && (_summary!['remaining']['total_money'] > 0 || _summary!['remaining']['total_rice'] > 0)
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.settings),
              label: const Text('Atur Penyaluran'),
              onPressed: () async {
                final needRefresh = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DistributionSettingsScreen(year: _selectedYear),
                  ),
                );

                if (needRefresh == true) {
                  _loadData(isRefresh: true);
                }
              },
            )
          : null,
      ),
    );
  }

  Widget _buildSummarySection() {
    final collected = _summary!['collected'];
    final distributed = _summary!['distributed'];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSizes.paddingMedium, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).brightness == Brightness.dark ? Colors.transparent : Colors.grey.shade200,
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Zakat Terkumpul ($_selectedYear)', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
              Text('Tersalurkan: ${distributed['count']} Jiwa', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.monetization_on, color: Colors.green, size: 20),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Total Uang', style: TextStyle(fontSize: 10, color: Colors.grey)),
                          Text(Formatters.currency(collected['total_money']), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          Text('Sisa: ${Formatters.currency(_summary!['remaining']['total_money'])}', style: const TextStyle(fontSize: 9, color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.grain, color: Colors.orange, size: 20),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Total Beras', style: TextStyle(fontSize: 10, color: Colors.grey)),
                          Text('${Formatters.decimal(collected['total_rice'], decimals: 1)} kg', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          Text('Sisa: ${Formatters.decimal(_summary!['remaining']['total_rice'], decimals: 1)} kg', style: const TextStyle(fontSize: 9, color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
