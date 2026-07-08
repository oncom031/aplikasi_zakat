import 'package:flutter/material.dart';
import '../../models/zakat_transaction.dart';
import '../../services/transaction_service.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/zakat_background.dart';
import 'transaction_detail_screen.dart';

class TransactionListScreen extends StatefulWidget {
  const TransactionListScreen({super.key});

  @override
  State<TransactionListScreen> createState() => TransactionListScreenState();
}

class TransactionListScreenState extends State<TransactionListScreen> {
  void refreshData() {
    _loadTransactions(isRefresh: true);
  }

  List<ZakatTransaction> _transactions = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _errorMessage;
  
  // Filters
  final _searchController = TextEditingController();
  String _selectedType = 'all';
  int _currentPage = 1;
  bool _hasMore = true;
  
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadTransactions();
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

  Future<void> _loadTransactions({bool isRefresh = false}) async {
    if (isRefresh) {
      setState(() {
        _currentPage = 1;
        _hasMore = true;
        _transactions.clear();
      });
    }

    setState(() {
      _isLoading = isRefresh || _currentPage == 1;
      _errorMessage = null;
    });

    try {
      final result = await TransactionService.getTransactions(
        page: _currentPage,
        search: _searchController.text.isEmpty ? null : _searchController.text,
        type: _selectedType == 'all' ? null : _selectedType,
      );

      if (result['success'] == true) {
        final newTransactions = result['data'] as List<ZakatTransaction>;
        final meta = result['meta'];
        
        setState(() {
          if (_currentPage == 1) {
            _transactions = newTransactions;
          } else {
            _transactions.addAll(newTransactions);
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
    await _loadTransactions();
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
                  const Text('Filter Transaksi', style: AppTextStyles.heading3),
                  const SizedBox(height: AppSizes.paddingMedium),
                  const Text('Jenis Bayar', style: AppTextStyles.bodyLarge),
                  const SizedBox(height: AppSizes.paddingSmall),
                  Wrap(
                    spacing: 8,
                    children: [
                      _buildFilterChip('Semua', 'all', setModalState),
                      _buildFilterChip('Beras', 'beras', setModalState),
                      _buildFilterChip('Uang', 'uang', setModalState),
                    ],
                  ),
                  const SizedBox(height: AppSizes.paddingLarge),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _loadTransactions(isRefresh: true);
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

  Widget _buildFilterChip(String label, String value, StateSetter setModalState) {
    return FilterChip(
      label: Text(label),
      selected: _selectedType == value,
      onSelected: (selected) {
        setModalState(() {
          _selectedType = value;
        });
        setState(() {
          _selectedType = value;
        });
      },
      selectedColor: AppColors.primary.withOpacity(0.2),
      checkmarkColor: AppColors.primary,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: ZakatBackground(
        child: Column(
          children: [
            // Search bar
            Container(
              color: Theme.of(context).cardTheme.color ?? Colors.white,
              padding: const EdgeInsets.all(AppSizes.paddingMedium),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Cari nama muzakki atau kode transaksi...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            _loadTransactions(isRefresh: true);
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                  ),
                  filled: true,
                  fillColor: AppColors.background.withOpacity(0.5),
                ),
                onSubmitted: (value) => _loadTransactions(isRefresh: true),
              ),
            ),
            
            // Transaction list
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage != null
                      ? _buildErrorView()
                      : _transactions.isEmpty
                          ? const EmptyState(
                              icon: Icons.receipt_long,
                              title: 'Belum Ada Transaksi',
                              message: 'Transaksi yang Anda buat akan muncul di sini',
                            )
                          : RefreshIndicator(
                              onRefresh: () => _loadTransactions(isRefresh: true),
                              child: ListView.builder(
                                controller: _scrollController,
                                padding: const EdgeInsets.all(AppSizes.paddingMedium),
                                itemCount: _transactions.length + (_hasMore ? 1 : 0),
                                itemBuilder: (context, index) {
                                  if (index == _transactions.length) {
                                    return const Center(
                                      child: Padding(
                                        padding: EdgeInsets.all(AppSizes.paddingMedium),
                                        child: CircularProgressIndicator(),
                                      ),
                                    );
                                  }
                                  
                                  final transaction = _transactions[index];
                                  return _buildTransactionItem(transaction);
                                },
                              ),
                            ),
            ),
          ],
        ),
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
              onPressed: () => _loadTransactions(isRefresh: true),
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

  Widget _buildTransactionItem(ZakatTransaction transaction) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.paddingSmall),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
      ),
      child: InkWell(
        onTap: () async {
          final needRefresh = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => TransactionDetailScreen(transaction: transaction),
            ),
          );
          if (needRefresh == true) {
            _loadTransactions(isRefresh: true);
          }
        },
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      transaction.muzakki?.name ?? 'Unknown',
                      style: AppTextStyles.heading3.copyWith(fontSize: 16),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: transaction.isBeras
                          ? Theme.of(context).colorScheme.tertiaryContainer
                          : Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          transaction.isBeras ? Icons.grain : Icons.attach_money,
                          size: 14,
                          color: transaction.isBeras
                              ? Theme.of(context).colorScheme.onTertiaryContainer
                              : Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          transaction.isBeras ? 'Beras' : 'Uang',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: transaction.isBeras
                                ? Theme.of(context).colorScheme.onTertiaryContainer
                                : Theme.of(context).colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                transaction.transactionCode,
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 14, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    transaction.paymentDateFormatted,
                    style: AppTextStyles.bodySmall,
                  ),
                  const SizedBox(width: 12),
                  const Icon(Icons.people, size: 14, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    '${transaction.numberOfPeople} jiwa',
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                transaction.formattedAmount,
                style: AppTextStyles.heading3.copyWith(
                  color: AppColors.primary,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
