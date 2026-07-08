import 'package:flutter/material.dart';
import '../../services/zakat_distribution_service.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/loading_overlay.dart';
import '../../widgets/zakat_background.dart';
import 'distribution_execution_screen.dart';

class DistributionSettingsScreen extends StatefulWidget {
  final int year;

  const DistributionSettingsScreen({
    super.key,
    required this.year,
  });

  @override
  State<DistributionSettingsScreen> createState() => _DistributionSettingsScreenState();
}

class _DistributionSettingsScreenState extends State<DistributionSettingsScreen> {
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  double _totalMoney = 0.0;
  double _totalRice = 0.0;

  // Asnaf percentages maps
  final Map<String, double> _moneyPercentages = {
    'fakir': 0.0,
    'miskin': 0.0,
    'amil': 0.0,
    'muallaf': 0.0,
    'riqab': 0.0,
    'gharim': 0.0,
    'fisabilillah': 0.0,
    'ibnu_sabil': 0.0,
  };

  final Map<String, double> _ricePercentages = {
    'fakir': 0.0,
    'miskin': 0.0,
    'amil': 0.0,
    'muallaf': 0.0,
    'riqab': 0.0,
    'gharim': 0.0,
    'fisabilillah': 0.0,
    'ibnu_sabil': 0.0,
  };

  // Controllers for bidirectional updates
  final Map<String, TextEditingController> _moneyPercentControllers = {};
  final Map<String, TextEditingController> _moneyRupiahControllers = {};
  final Map<String, TextEditingController> _ricePercentControllers = {};
  final Map<String, TextEditingController> _riceKgControllers = {};

  final List<Map<String, String>> _asnafMetadata = [
    {'key': 'fakir', 'label': 'Fakir', 'desc': 'Keluarga sangat kekurangan'},
    {'key': 'miskin', 'label': 'Miskin', 'desc': 'Keluarga berpenghasilan rendah'},
    {'key': 'amil', 'label': 'Amil', 'desc': 'Pengelola zakat masjid'},
    {'key': 'muallaf', 'label': 'Mu\'allaf', 'desc': 'Orang yang baru masuk Islam'},
    {'key': 'riqab', 'label': 'Riqab', 'desc': 'Hamba sahaya / korban trafficking'},
    {'key': 'gharim', 'label': 'Gharim', 'desc': 'Orang terlilit hutang mendesak'},
    {'key': 'fisabilillah', 'label': 'Fisabilillah', 'desc': 'Pekerja di jalan Allah'},
    {'key': 'ibnu_sabil', 'label': 'Ibnu Sabil', 'desc': 'Musafir yang kekurangan bekal'},
  ];

  @override
  void initState() {
    super.initState();
    // Initialize controllers
    for (var meta in _asnafMetadata) {
      final key = meta['key']!;
      _moneyPercentControllers[key] = TextEditingController();
      _moneyRupiahControllers[key] = TextEditingController();
      _ricePercentControllers[key] = TextEditingController();
      _riceKgControllers[key] = TextEditingController();
    }
    _loadSettings();
  }

  @override
  void dispose() {
    // Dispose controllers
    _moneyPercentControllers.forEach((_, c) => c.dispose());
    _moneyRupiahControllers.forEach((_, c) => c.dispose());
    _ricePercentControllers.forEach((_, c) => c.dispose());
    _riceKgControllers.forEach((_, c) => c.dispose());
    super.dispose();
  }

  Future<void> _loadSettings() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // 1. Load summary to get total money and rice
      final summaryResult = await ZakatDistributionService.getSummary(widget.year);
      if (summaryResult['success'] == true) {
        final summaryData = summaryResult['data'];
        _totalMoney = (summaryData['collected']['total_money'] as num).toDouble();
        _totalRice = (summaryData['collected']['total_rice'] as num).toDouble();
      }

      // 2. Load settings percentages
      final result = await ZakatDistributionService.getSettings(widget.year);

      if (result['success'] == true) {
        final data = result['data'] as Map<String, dynamic>;
        final moneyData = data['money'] as Map<String, dynamic>;
        final riceData = data['rice'] as Map<String, dynamic>;

        setState(() {
          // Populate money
          moneyData.forEach((key, value) {
            if (_moneyPercentages.containsKey(key)) {
              final double percentVal = (value as num).toDouble();
              _moneyPercentages[key] = percentVal;
              _moneyPercentControllers[key]!.text = percentVal.toStringAsFixed(percentVal % 1 == 0 ? 0 : 2);
              _moneyRupiahControllers[key]!.text = (_totalMoney * (percentVal / 100)).toStringAsFixed(0);
            }
          });

          // Populate rice
          riceData.forEach((key, value) {
            if (_ricePercentages.containsKey(key)) {
              final double percentVal = (value as num).toDouble();
              _ricePercentages[key] = percentVal;
              _ricePercentControllers[key]!.text = percentVal.toStringAsFixed(percentVal % 1 == 0 ? 0 : 2);
              _riceKgControllers[key]!.text = (_totalRice * (percentVal / 100)).toStringAsFixed(1);
            }
          });

          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = result['message'] ?? 'Gagal memuat pengaturan';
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

  double get _totalMoneyPercentage {
    return _moneyPercentages.values.fold(0.0, (sum, val) => sum + val);
  }

  double get _totalRicePercentage {
    return _ricePercentages.values.fold(0.0, (sum, val) => sum + val);
  }

  Future<void> _handleSaveAndContinue() async {
    final totalMoney = _totalMoneyPercentage;
    final totalRice = _totalRicePercentage;

    if (totalMoney > 100.01) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Total alokasi uang (${totalMoney.toStringAsFixed(2)}%) melebihi batas maksimal 100%'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (totalRice > 100.01) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Total alokasi beras (${totalRice.toStringAsFixed(2)}%) melebihi batas maksimal 100%'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final result = await ZakatDistributionService.saveSettings(widget.year, _moneyPercentages, _ricePercentages);

      setState(() => _isSaving = false);

      if (result['success'] == true) {
        if (!mounted) return;
        
        // Push to Simulation / Execution Screen
        final distributed = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DistributionExecutionScreen(year: widget.year),
          ),
        );

        if (distributed == true && mounted) {
          Navigator.pop(context, true); // Pop back to history screen and refresh
        }
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Gagal menyimpan pengaturan'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() => _isSaving = false);
      if (!mounted) return;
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
    final totalMoney = _totalMoneyPercentage;
    final totalRice = _totalRicePercentage;
    final isMoneyValid = totalMoney <= 100.01;
    final isRiceValid = totalRice <= 100.01;

    return LoadingOverlay(
      isLoading: _isSaving,
      child: ZakatBackground(
        child: DefaultTabController(
          length: 2,
          child: Scaffold(
            backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text('Alokasi Zakat (${widget.year})'),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            bottom: const TabBar(
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              indicatorColor: Colors.white,
              tabs: [
                Tab(icon: Icon(Icons.monetization_on_outlined), text: 'Alokasi Uang'),
                Tab(icon: Icon(Icons.grain_outlined), text: 'Alokasi Beras'),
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
                            onPressed: _loadSettings,
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        Expanded(
                          child: TabBarView(
                            children: [
                              _buildMoneyAllocationTab(totalMoney, isMoneyValid),
                              _buildRiceAllocationTab(totalRice, isRiceValid),
                            ],
                          ),
                        ),
                        
                        // Bottom Save Button
                        Container(
                          padding: const EdgeInsets.all(AppSizes.paddingMedium),
                          color: Theme.of(context).cardTheme.color ?? Colors.white,
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: isMoneyValid && isRiceValid && (totalMoney > 0 || totalRice > 0)
                                  ? _handleSaveAndContinue
                                  : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              child: const Text('Simpan & Tampilkan Simulasi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            ),
                          ),
                        ),
                      ],
                    ),
          ),
        ),
      ),
    );
  }

  Widget _buildMoneyAllocationTab(double total, bool isValid) {
    return Column(
      children: [
        _buildTotalBanner('Uang', total, isValid),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(AppSizes.paddingMedium),
            itemCount: _asnafMetadata.length,
            itemBuilder: (context, index) {
              final meta = _asnafMetadata[index];
              final key = meta['key']!;
              final label = meta['label']!;
              final desc = meta['desc']!;
              final value = _moneyPercentages[key] ?? 0.0;

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Label & Description
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(label, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                              Text(desc, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                            ],
                          ),
                          Text(
                            'Total Uang: ${Formatters.currency(_totalMoney)}',
                            style: const TextStyle(fontSize: 10, color: Colors.grey),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Bidirectional inputs (Percentage & Rupiah)
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextField(
                              controller: _moneyPercentControllers[key],
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'Alokasi (%)',
                                suffixText: '%',
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              ),
                              onChanged: (val) {
                                final parsed = double.tryParse(val) ?? 0.0;
                                if (parsed >= 0 && parsed <= 100) {
                                  setState(() {
                                    _moneyPercentages[key] = parsed;
                                    final rupiahVal = _totalMoney * (parsed / 100);
                                    _moneyRupiahControllers[key]!.text = rupiahVal.toStringAsFixed(0);
                                  });
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 3,
                            child: TextField(
                              controller: _moneyRupiahControllers[key],
                              keyboardType: TextInputType.number,
                              enabled: _totalMoney > 0,
                              decoration: InputDecoration(
                                labelText: 'Nilai Rupiah (Rp)',
                                prefixText: 'Rp ',
                                border: const OutlineInputBorder(),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                disabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Theme.of(context).disabledColor)),
                              ),
                              onChanged: (val) {
                                final cleanVal = val.replaceAll(RegExp(r'[^0-9]'), '');
                                final parsed = double.tryParse(cleanVal) ?? 0.0;
                                if (_totalMoney > 0) {
                                  final double computedPercent = (parsed / _totalMoney) * 100;
                                  final double limitedPercent = computedPercent > 100.0 ? 100.0 : computedPercent;
                                  setState(() {
                                    _moneyPercentages[key] = limitedPercent;
                                    _moneyPercentControllers[key]!.text = limitedPercent.toStringAsFixed(limitedPercent % 1 == 0 ? 0 : 2);
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Slider for visual adjustment
                      Slider(
                        value: value > 100 ? 100 : value,
                        min: 0,
                        max: 100,
                        divisions: 100,
                        activeColor: AppColors.primary,
                        inactiveColor: Colors.grey.shade300,
                        onChanged: (val) {
                          setState(() {
                            _moneyPercentages[key] = val;
                            _moneyPercentControllers[key]!.text = val.toStringAsFixed(val % 1 == 0 ? 0 : 2);
                            _moneyRupiahControllers[key]!.text = (_totalMoney * (val / 100)).toStringAsFixed(0);
                          });
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRiceAllocationTab(double total, bool isValid) {
    return Column(
      children: [
        _buildTotalBanner('Beras', total, isValid),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(AppSizes.paddingMedium),
            itemCount: _asnafMetadata.length,
            itemBuilder: (context, index) {
              final meta = _asnafMetadata[index];
              final key = meta['key']!;
              final label = meta['label']!;
              final desc = meta['desc']!;
              final value = _ricePercentages[key] ?? 0.0;

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Label & Description
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(label, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                              Text(desc, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                            ],
                          ),
                          Text(
                            'Total Beras: ${Formatters.decimal(_totalRice, decimals: 1)} kg',
                            style: const TextStyle(fontSize: 10, color: Colors.grey),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Bidirectional inputs (Percentage & Kg Beras)
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextField(
                              controller: _ricePercentControllers[key],
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'Alokasi (%)',
                                suffixText: '%',
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              ),
                              onChanged: (val) {
                                final parsed = double.tryParse(val) ?? 0.0;
                                if (parsed >= 0 && parsed <= 100) {
                                  setState(() {
                                    _ricePercentages[key] = parsed;
                                    final kgVal = _totalRice * (parsed / 100);
                                    _riceKgControllers[key]!.text = kgVal.toStringAsFixed(1);
                                  });
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 3,
                            child: TextField(
                              controller: _riceKgControllers[key],
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              enabled: _totalRice > 0,
                              decoration: InputDecoration(
                                labelText: 'Berat Beras (kg)',
                                suffixText: 'kg',
                                border: const OutlineInputBorder(),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                disabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Theme.of(context).disabledColor)),
                              ),
                              onChanged: (val) {
                                final cleanVal = val.replaceAll(RegExp(r'[^0-9.]'), '');
                                final parsed = double.tryParse(cleanVal) ?? 0.0;
                                if (_totalRice > 0) {
                                  final double computedPercent = (parsed / _totalRice) * 100;
                                  final double limitedPercent = computedPercent > 100.0 ? 100.0 : computedPercent;
                                  setState(() {
                                    _ricePercentages[key] = limitedPercent;
                                    _ricePercentControllers[key]!.text = limitedPercent.toStringAsFixed(limitedPercent % 1 == 0 ? 0 : 2);
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Slider for visual adjustment
                      Slider(
                        value: value > 100 ? 100 : value,
                        min: 0,
                        max: 100,
                        divisions: 100,
                        activeColor: AppColors.primary,
                        inactiveColor: Colors.grey.shade300,
                        onChanged: (val) {
                          setState(() {
                            _ricePercentages[key] = val;
                            _ricePercentControllers[key]!.text = val.toStringAsFixed(val % 1 == 0 ? 0 : 2);
                            _riceKgControllers[key]!.text = (_totalRice * (val / 100)).toStringAsFixed(1);
                          });
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTotalBanner(String type, double total, bool isValid) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final Color bgColor = isValid
        ? theme.colorScheme.primaryContainer.withOpacity(isDark ? 0.2 : 0.4)
        : theme.colorScheme.errorContainer.withOpacity(isDark ? 0.2 : 0.4);
        
    final Color textColor = isValid
        ? (isDark ? theme.colorScheme.primary : const Color(0xFF2E7D32))
        : theme.colorScheme.error;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingMedium, vertical: 12),
      color: bgColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                isValid ? Icons.check_circle_outline : Icons.error_outline,
                color: textColor,
              ),
              const SizedBox(width: 8),
              Text('Total Alokasi $type:', style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          Text(
            '${total.toStringAsFixed(2)}% / 100%',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
