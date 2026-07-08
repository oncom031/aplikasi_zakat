import 'package:flutter/material.dart';
import '../../models/mustahik.dart';
import '../../services/api_service.dart';
import '../../services/mustahik_service.dart';
import '../../utils/constants.dart';
import '../../widgets/loading_overlay.dart';
import 'mustahik_form_screen.dart';

class MustahikDetailScreen extends StatefulWidget {
  final int mustahikId;
  final int initialYear;

  const MustahikDetailScreen({
    super.key,
    required this.mustahikId,
    required this.initialYear,
  });

  @override
  State<MustahikDetailScreen> createState() => _MustahikDetailScreenState();
}

class _MustahikDetailScreenState extends State<MustahikDetailScreen> {
  Mustahik? _mustahik;
  bool _isLoading = true;
  bool _isDeleting = false;
  String? _errorMessage;
  late int _currentYear;
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _currentYear = widget.initialYear;
    _checkRole();
    _loadDetail();
  }

  Future<void> _checkRole() async {
    final userData = await ApiService.getUserData();
    if (userData != null && mounted) {
      setState(() {
        _isAdmin = userData['role'] == UserRole.admin;
      });
    }
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await MustahikService.getMustahikDetail(
        widget.mustahikId,
        year: _currentYear,
      );

      if (result['success'] == true) {
        setState(() {
          _mustahik = result['data'] as Mustahik;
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

  Future<void> _handleDeleteMustahik() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Profil Mustahik'),
        content: const Text(
          'Apakah Anda yakin ingin menghapus profil mustahik ini? Seluruh riwayat kelayakan di tahun-tahun sebelumnya juga akan ikut terhapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus Semua', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      if (!mounted) return;
      setState(() => _isDeleting = true);
      
      final result = await MustahikService.deleteMustahik(widget.mustahikId);
      
      if (!mounted) return;
      setState(() => _isDeleting = false);

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profil mustahik berhasil dihapus'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true); // Pop with refresh code
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Gagal menghapus data'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _handleDeleteYearlyStatus() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Hapus Kelayakan Tahun $_currentYear'),
        content: Text(
          'Apakah Anda yakin ingin menghapus kelayakan mustahik di tahun $_currentYear saja? Data profil dasar dan riwayat tahun lain tidak terhapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus Tahun Ini', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      if (!mounted) return;
      setState(() => _isDeleting = true);
      
      final result = await MustahikService.deleteYearlyStatus(widget.mustahikId, _currentYear);
      
      if (!mounted) return;
      setState(() => _isDeleting = false);

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status kelayakan tahun $_currentYear berhasil dihapus'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true); // Pop with refresh code
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Gagal menghapus data'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      isLoading: _isDeleting,
      child: Scaffold(
        backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Mustahik'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: _isAdmin
            ? [
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MustahikFormScreen(
                            mustahik: _mustahik,
                            defaultYear: _currentYear,
                          ),
                        ),
                      ).then((value) {
                        if (value == true) {
                          _loadDetail();
                        }
                      });
                    } else if (value == 'delete_year') {
                      _handleDeleteYearlyStatus();
                    } else if (value == 'delete_all') {
                      _handleDeleteMustahik();
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, color: Colors.blue),
                          SizedBox(width: 8),
                          Text('Edit Mustahik'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete_year',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, color: Colors.orange),
                          SizedBox(width: 8),
                          Text('Hapus Tahun Ini saja'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete_all',
                      child: Row(
                        children: [
                          Icon(Icons.delete_forever, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Hapus Mustahik (Semua)'),
                        ],
                      ),
                    ),
                  ],
                ),
              ]
            : null,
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
                        onPressed: _loadDetail,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSizes.paddingMedium),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Profile Card
                      _buildProfileCard(),
                      const SizedBox(height: AppSizes.paddingLarge),

                      // Yearly Status Card
                      _buildYearlyStatusCard(),
                      const SizedBox(height: AppSizes.paddingLarge),

                      // History Section
                      const Text(
                        'Riwayat Keanggotaan Mustahik',
                        style: AppTextStyles.heading3,
                      ),
                      const SizedBox(height: AppSizes.paddingSmall),
                      _buildHistoryList(),
                    ],
                  ),
                ),
      ),
    );
  }

  Widget _buildProfileCard() {
    if (_mustahik == null) return const SizedBox.shrink();

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: AppColors.primary,
                  radius: 24,
                  child: Icon(Icons.person, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _mustahik!.name,
                        style: AppTextStyles.heading3,
                      ),
                      if (_mustahik!.nik != null && _mustahik!.nik!.isNotEmpty)
                        Text(
                          'NIK: ${_mustahik!.nik}',
                          style: AppTextStyles.bodyMedium.copyWith(color: Colors.grey),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _buildDetailRow(Icons.phone, 'Nomor HP', _mustahik!.phone ?? '-'),
            const SizedBox(height: 12),
            _buildDetailRow(Icons.location_on, 'Alamat', _mustahik!.address ?? '-'),
          ],
        ),
      ),
    );
  }

  Widget _buildYearlyStatusCard() {
    if (_mustahik == null) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final asnafColor = _getAsnafColor(scheme, _mustahik!.asnafCategory);
    final statusColor = _getStatusColor(scheme, _mustahik!.status);

    // If no yearly status is found for this year
    if (_mustahik!.asnafCategory == null) {
      return Card(
        color: scheme.errorContainer.withOpacity(0.4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingLarge),
          child: Column(
            children: [
              Icon(Icons.warning_amber_rounded, color: scheme.error, size: 48),
              const SizedBox(height: 8),
              Text(
                'Tidak ada data kelayakan untuk tahun $_currentYear',
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold,
                  color: scheme.onErrorContainer,
                ),
                textAlign: TextAlign.center,
              ),
              if (_isAdmin) ...[
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MustahikFormScreen(
                          mustahik: _mustahik,
                          defaultYear: _currentYear,
                        ),
                      ),
                    ).then((value) {
                      if (value == true) {
                        _loadDetail();
                      }
                    });
                  },
                  icon: const Icon(Icons.add),
                  label: Text('Daftarkan Tahun $_currentYear'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Status Kelayakan ($_currentYear)',
                  style: AppTextStyles.heading3,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: statusColor),
                  ),
                  child: Text(
                    _getStatusText(_mustahik!.status).toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                const Text('Kategori Asnaf:', style: AppTextStyles.bodyMedium),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: asnafColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: asnafColor),
                  ),
                  child: Text(
                    _getAsnafText(_mustahik!.asnafCategory).toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: asnafColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Catatan/Keterangan:', style: AppTextStyles.bodyMedium),
            const SizedBox(height: 4),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _mustahik!.notes ?? 'Tidak ada catatan.',
                style: AppTextStyles.bodyLarge.copyWith(fontStyle: _mustahik!.notes == null ? FontStyle.italic : null),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryList() {
    if (_mustahik == null) return const SizedBox.shrink();

    final allStatuses = _mustahik!.allYearlyStatuses ?? [];

    if (allStatuses.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(AppSizes.paddingMedium),
          child: Text('Belum ada riwayat status kelayakan.', style: TextStyle(fontStyle: FontStyle.italic)),
        ),
      );
    }

    // Sort descending by year
    allStatuses.sort((a, b) => b.year.compareTo(a.year));

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: allStatuses.length,
      itemBuilder: (context, index) {
        final item = allStatuses[index];

        final scheme = Theme.of(context).colorScheme;
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          color: item.year == _currentYear ? scheme.primaryContainer.withOpacity(0.3) : null,
          child: ListTile(
            title: Text(
              'Tahun ${item.year}',
              style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text('Asnaf: ${_getAsnafText(item.asnafCategory)}', style: AppTextStyles.bodySmall),
                    const SizedBox(width: 12),
                    Text('Status: ${_getStatusText(item.status)}', style: AppTextStyles.bodySmall),
                  ],
                ),
                if (item.notes != null && item.notes!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text('Keterangan: ${item.notes}', style: AppTextStyles.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                ]
              ],
            ),
            trailing: item.year != _currentYear
                ? const Icon(Icons.arrow_forward_ios, size: 14)
                : Icon(Icons.check_circle, color: scheme.primary, size: 18),
            onTap: item.year != _currentYear
                ? () {
                    setState(() {
                      _currentYear = item.year;
                    });
                    _loadDetail();
                  }
                : null,
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 2),
              Text(value, style: AppTextStyles.bodyLarge),
            ],
          ),
        ),
      ],
    );
  }
}
