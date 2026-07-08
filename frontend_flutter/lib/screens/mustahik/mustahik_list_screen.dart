import 'package:flutter/material.dart';
import '../../models/mustahik.dart';
import '../../services/api_service.dart';
import '../../services/mustahik_service.dart';
import '../../utils/constants.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/zakat_background.dart';
import 'mustahik_form_screen.dart';
import 'mustahik_detail_screen.dart';

class MustahikListScreen extends StatefulWidget {
  const MustahikListScreen({super.key});

  @override
  State<MustahikListScreen> createState() => _MustahikListScreenState();
}

class _MustahikListScreenState extends State<MustahikListScreen> {
  List<Mustahik> _mustahiks = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _errorMessage;
  bool _isAdmin = false;

  // Filters
  final _searchController = TextEditingController();
  int _selectedYear = DateTime.now().year;
  String _selectedAsnaf = 'all';
  String _selectedStatus = 'all';
  int _currentPage = 1;
  bool _hasMore = true;

  final ScrollController _scrollController = ScrollController();

  final List<int> _yearOptions = List.generate(10, (index) => DateTime.now().year - 5 + index);
  
  final List<Map<String, String>> _asnafOptions = [
    {'value': 'all', 'label': 'Semua Asnaf'},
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
    {'value': 'all', 'label': 'Semua Status'},
    {'value': 'layak', 'label': 'Layak'},
    {'value': 'tidak_layak', 'label': 'Tidak Layak'},
    {'value': 'sudah_menerima', 'label': 'Sudah Menerima'},
  ];

  @override
  void initState() {
    super.initState();
    _checkRole();
    _loadMustahiks();
    _scrollController.addListener(_onScroll);
  }

  Future<void> _checkRole() async {
    final userData = await ApiService.getUserData();
    if (userData != null && mounted) {
      setState(() {
        _isAdmin = userData['role'] == UserRole.admin;
      });
    }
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

  Future<void> _loadMustahiks({bool isRefresh = false}) async {
    if (isRefresh) {
      setState(() {
        _currentPage = 1;
        _hasMore = true;
        _mustahiks.clear();
      });
    }

    setState(() {
      _isLoading = isRefresh || _currentPage == 1;
      _errorMessage = null;
    });

    try {
      final result = await MustahikService.getMustahiks(
        page: _currentPage,
        search: _searchController.text.isEmpty ? null : _searchController.text,
        year: _selectedYear,
        asnafCategory: _selectedAsnaf == 'all' ? null : _selectedAsnaf,
        status: _selectedStatus == 'all' ? null : _selectedStatus,
        yearOnly: true, // Only show mustahiks registered in the selected year
      );

      if (result['success'] == true) {
        final newMustahiks = result['data'] as List<Mustahik>;
        final meta = result['meta'];

        setState(() {
          if (_currentPage == 1) {
            _mustahiks = newMustahiks;
          } else {
            _mustahiks.addAll(newMustahiks);
          }
          _hasMore = meta['current_page'] < meta['last_page'];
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

  Future<void> _loadMore() async {
    setState(() => _isLoadingMore = true);
    _currentPage++;
    await _loadMustahiks();
    setState(() => _isLoadingMore = false);
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(AppSizes.paddingLarge),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Filter Mustahik', style: AppTextStyles.heading3),
                  const SizedBox(height: AppSizes.paddingMedium),
                  
                  // Asnaf Filter
                  const Text('Kategori Asnaf', style: AppTextStyles.bodyMedium),
                  const SizedBox(height: AppSizes.paddingSmall),
                  DropdownButtonFormField<String>(
                    value: _selectedAsnaf,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: _asnafOptions.map((opt) {
                      return DropdownMenuItem<String>(
                        value: opt['value'],
                        child: Text(opt['label']!),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setModalState(() {
                        _selectedAsnaf = val!;
                      });
                    },
                  ),
                  const SizedBox(height: AppSizes.paddingMedium),

                  // Status Filter
                  const Text('Status Kelayakan', style: AppTextStyles.bodyMedium),
                  const SizedBox(height: AppSizes.paddingSmall),
                  DropdownButtonFormField<String>(
                    value: _selectedStatus,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: _statusOptions.map((opt) {
                      return DropdownMenuItem<String>(
                        value: opt['value'],
                        child: Text(opt['label']!),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setModalState(() {
                        _selectedStatus = val!;
                      });
                    },
                  ),
                  const SizedBox(height: AppSizes.paddingLarge),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _loadMustahiks(isRefresh: true);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Terapkan Filter'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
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

  Color _getStatusColor(ColorScheme scheme, String? status) {
    switch (status?.toLowerCase()) {
      case 'layak':
        return scheme.primary;
      case 'tidak_layak':
        return scheme.error;
      case 'sudah_menerima':
        return scheme.secondary;
      default:
        return scheme.outline;
    }
  }

  String _getStatusText(String? status) {
    switch (status?.toLowerCase()) {
      case 'layak':
        return 'Layak';
      case 'tidak_layak':
        return 'Tidak Layak';
      case 'sudah_menerima':
        return 'Sudah Menerima';
      default:
        return status ?? '-';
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Kelola Mustahik'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
            tooltip: 'Filter',
          ),
        ],
      ),
      body: ZakatBackground(
        child: Column(
          children: [
            // Search & Year Bar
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
                      hintText: 'Cari nama, NIK, No. HP...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                _loadMustahiks(isRefresh: true);
                              },
                            )
                          : null,
                      border: const OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(8)),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    onSubmitted: (value) => _loadMustahiks(isRefresh: true),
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
                        _loadMustahiks(isRefresh: true);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          
          // Mustahik List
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
                              onPressed: () => _loadMustahiks(isRefresh: true),
                              child: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      )
                    : _mustahiks.isEmpty
                        ? const EmptyState(
                            title: 'Tidak Ada Data',
                            message: 'Tidak ada data mustahik untuk filter ini.',
                            icon: Icons.people_outline,
                          )
                        : RefreshIndicator(
                            onRefresh: () => _loadMustahiks(isRefresh: true),
                            child: ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.all(AppSizes.paddingSmall),
                              itemCount: _mustahiks.length + (_isLoadingMore ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index == _mustahiks.length) {
                                  return const Padding(
                                    padding: EdgeInsets.all(AppSizes.paddingMedium),
                                    child: Center(child: CircularProgressIndicator()),
                                  );
                                }

                                final mustahik = _mustahiks[index];
                                final scheme = Theme.of(context).colorScheme;
                                final asnafColor = _getAsnafColor(scheme, mustahik.asnafCategory);
                                final statusColor = _getStatusColor(scheme, mustahik.status);

                                return Card(
                                  margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.all(12),
                                    title: Text(
                                      mustahik.name,
                                      style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: 4),
                                        if (mustahik.nik != null && mustahik.nik!.isNotEmpty)
                                          Text('NIK: ${mustahik.nik}', style: AppTextStyles.bodySmall),
                                        if (mustahik.phone != null && mustahik.phone!.isNotEmpty)
                                          Text('HP: ${mustahik.phone}', style: AppTextStyles.bodySmall),
                                        if (mustahik.address != null && mustahik.address!.isNotEmpty)
                                          Text(
                                            mustahik.address!,
                                            style: AppTextStyles.bodySmall,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: asnafColor.withOpacity(0.1),
                                                borderRadius: BorderRadius.circular(4),
                                                border: Border.all(color: asnafColor),
                                              ),
                                              child: Text(
                                                _getAsnafText(mustahik.asnafCategory).toUpperCase(),
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                  color: asnafColor,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: statusColor.withOpacity(0.1),
                                                borderRadius: BorderRadius.circular(4),
                                                border: Border.all(color: statusColor),
                                              ),
                                              child: Text(
                                                _getStatusText(mustahik.status).toUpperCase(),
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                  color: statusColor,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    trailing: const Icon(Icons.chevron_right),
                                    onTap: () async {
                                      final needRefresh = await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => MustahikDetailScreen(
                                            mustahikId: mustahik.id,
                                            initialYear: _selectedYear,
                                          ),
                                        ),
                                      );

                                      if (needRefresh == true) {
                                        _loadMustahiks(isRefresh: true);
                                      }
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    ),
      floatingActionButton: _isAdmin
          ? FloatingActionButton(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              child: const Icon(Icons.add),
              onPressed: () async {
                final needRefresh = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MustahikFormScreen(defaultYear: _selectedYear),
                  ),
                );

                if (needRefresh == true) {
                  _loadMustahiks(isRefresh: true);
                }
              },
            )
          : null,
    );
  }
}
