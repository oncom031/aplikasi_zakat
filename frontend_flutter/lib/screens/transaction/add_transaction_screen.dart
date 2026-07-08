import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/zakat_type.dart';
import '../../models/rice_type.dart';
import '../../services/transaction_service.dart';
import '../../services/zakat_type_service.dart';
import '../../services/rice_type_service.dart';
import '../../utils/constants.dart';
import '../../utils/currency_input_formatter.dart';
import '../../widgets/loading_overlay.dart';
import '../../widgets/zakat_background.dart';
import 'transaction_detail_screen.dart';
import 'widgets/muzakki_form_section.dart';
import 'widgets/zakat_form_section.dart';
import 'widgets/payment_summary_card.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final _nameController = TextEditingController();
  final _nikController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _numberOfPeopleController = TextEditingController();
  final _amountRiceController = TextEditingController();
  final _infaqController = TextEditingController();
  final _notesController = TextEditingController();
  
  // State
  List<ZakatType> _zakatTypes = [];
  List<RiceType> _riceTypes = [];
  ZakatType? _selectedZakatType;
  RiceType? _selectedRiceType;
  String _paymentType = PaymentType.beras;
  DateTime _paymentDate = DateTime.now();
  bool _isLoading = false;
  bool _isLoadingTypes = true;
  Timer? _debounceTimer;
  
  // Calculation state
  double _zakatAmount = 0;
  double _infaqAmount = 0;
  double _totalAmount = 0;
  String? _riceTypeName;

  @override
  void initState() {
    super.initState();
    _loadData();
    _numberOfPeopleController.addListener(_onNumberOfPeopleChanged);
    _infaqController.addListener(_onInfaqChanged);
    _amountRiceController.addListener(_onRiceAmountChanged);
  }

  void _onRiceAmountChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _nameController.dispose();
    _nikController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _numberOfPeopleController.dispose();
    _amountRiceController.dispose();
    _infaqController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    await Future.wait([
      _loadZakatTypes(),
      _loadRiceTypes(),
    ]);
    setState(() => _isLoadingTypes = false);
  }

  Future<void> _loadZakatTypes() async {
    final result = await ZakatTypeService.getZakatTypes();
    if (result['success'] == true) {
      final List<ZakatType> allTypes = result['data'];
      setState(() {
        _zakatTypes = allTypes.where((type) => type.slug == 'fitrah').toList();
        _selectedZakatType = _zakatTypes.isNotEmpty ? _zakatTypes.first : null;
      });
    }
  }

  Future<void> _loadRiceTypes() async {
    final result = await RiceTypeService.getRiceTypes();
    if (result['success'] == true) {
      setState(() {
        _riceTypes = result['data'];
        if (_riceTypes.isNotEmpty) {
          _selectedRiceType = _riceTypes.first;
        }
      });
    }
  }

  void _onNumberOfPeopleChanged() {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      final numberOfPeople = int.tryParse(_numberOfPeopleController.text);
      if (numberOfPeople != null && numberOfPeople > 0) {
        _calculateAmount(numberOfPeople);
      } else {
        setState(() {
          _zakatAmount = 0;
          _infaqAmount = 0;
          _totalAmount = 0;
        });
      }
    });
  }

  void _onInfaqChanged() {
    final infaqValue = CurrencyInputFormatter.parse(_infaqController.text);
    _infaqAmount = infaqValue.toDouble();
    
    if (_paymentType == PaymentType.uang && _numberOfPeopleController.text.isNotEmpty) {
      if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
      
      _debounceTimer = Timer(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        final numberOfPeople = int.tryParse(_numberOfPeopleController.text);
        if (numberOfPeople != null && numberOfPeople > 0) {
          _calculateAmount(numberOfPeople);
        }
      });
    }
  }

  Future<void> _calculateAmount(int numberOfPeople) async {
    try {
      final result = await TransactionService.calculateAmount(
        numberOfPeople: numberOfPeople,
        paymentType: _paymentType,
        riceTypeId: _selectedRiceType?.id,
      );

      if (result['success'] == true) {
        final data = result['data'];
        final suggestedRice = _toDouble(data['suggested_rice']);
        final suggestedMoney = _toDouble(data['suggested_money']);
        final riceTypeName = data['rice_type_name'] as String?;

        setState(() {
          if (_paymentType == PaymentType.beras) {
            _amountRiceController.text = suggestedRice.toString();
            _zakatAmount = suggestedMoney;
            _totalAmount = suggestedMoney;
          } else {
            _zakatAmount = suggestedMoney;
            _totalAmount = _zakatAmount + _infaqAmount;
            _riceTypeName = riceTypeName;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _paymentDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _paymentDate = picked);
    }
  }

  String _formatDate(DateTime date) {
    const monthNames = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return '${date.day} ${monthNames[date.month - 1]} ${date.year}';
  }

  void _onPaymentTypeChanged(String type) {
    setState(() {
      _paymentType = type;
      _zakatAmount = 0;
      _infaqAmount = 0;
      _totalAmount = 0;
    });
    
    if (_numberOfPeopleController.text.isNotEmpty) {
      final numberOfPeople = int.tryParse(_numberOfPeopleController.text);
      if (numberOfPeople != null && numberOfPeople > 0) {
        _calculateAmount(numberOfPeople);
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mohon lengkapi form dengan benar')),
      );
      return;
    }

    if (_selectedZakatType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih jenis zakat')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final data = {
        'muzakki_name': _nameController.text.trim(),
        'muzakki_nik': _nikController.text.trim().isEmpty ? null : _nikController.text.trim(),
        'muzakki_phone': _phoneController.text.trim(),
        'muzakki_address': _addressController.text.trim(),
        'zakat_type_id': _selectedZakatType!.id,
        'rice_type_id': _selectedRiceType?.id,
        'payment_type': _paymentType,
        'number_of_people': int.parse(_numberOfPeopleController.text),
        'payment_date': _paymentDate.toIso8601String().split('T')[0],
        'notes': _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      };

      if (_paymentType == PaymentType.beras) {
        data['amount_rice'] = double.parse(_amountRiceController.text);
      } else {
        data['amount_money'] = _totalAmount;
        if (_infaqAmount > 0) {
          data['infaq_amount'] = _infaqAmount;
        }
      }

      final result = await TransactionService.createTransaction(data);

      setState(() => _isLoading = false);

      if (result['success'] == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Transaksi berhasil'),
            backgroundColor: AppColors.success,
          ),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => TransactionDetailScreen(
              transaction: result['data'],
            ),
          ),
        );
      } else if (mounted) {
        String errorMsg = result['message'] ?? 'Gagal menyimpan transaksi';
        
        // Check for specific validation errors from Laravel response
        if (result['errors'] != null && result['errors'] is Map) {
          final errors = result['errors'] as Map;
          final buffer = StringBuffer();
          errors.forEach((key, value) {
            if (value is List) {
              buffer.write('\n• ${value.join(', ')}');
            } else {
              buffer.write('\n• $value');
            }
          });
          errorMsg += '\n' + buffer.toString();
        }

        // Print to debug log for developer visibility
        debugPrint('Zakat Transaction Submit Error: $errorMsg');

        // Show detailed user-friendly warning dialog
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.error_outline, color: AppColors.error),
                SizedBox(width: 10),
                Text('Gagal Menyimpan'),
              ],
            ),
            content: Text(
              errorMsg,
              style: const TextStyle(fontSize: 14),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Tutup'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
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

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      isLoading: _isLoading,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Bayar Zakat Fitrah'),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        body: _isLoadingTypes
            ? const Center(child: CircularProgressIndicator())
            : ZakatBackground(
                child: Column(
                  children: [
                  // Form (scrollable)
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSizes.paddingMedium),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionHeader('Data Muzakki'),
                            const SizedBox(height: AppSizes.paddingMedium),
                            MuzakkiFormSection(
                              nameController: _nameController,
                              nikController: _nikController,
                              phoneController: _phoneController,
                              addressController: _addressController,
                            ),
                            
                            const SizedBox(height: AppSizes.paddingLarge),
                            
                            _buildSectionHeader('Data Zakat'),
                            const SizedBox(height: AppSizes.paddingMedium),
                            ZakatFormSection(
                              zakatTypes: _zakatTypes,
                              selectedZakatType: _selectedZakatType,
                              onZakatTypeChanged: (value) => setState(() => _selectedZakatType = value),
                              riceTypes: _riceTypes,
                              selectedRiceType: _selectedRiceType,
                              onRiceTypeChanged: (value) {
                                setState(() => _selectedRiceType = value);
                                if (_numberOfPeopleController.text.isNotEmpty) {
                                  final num = int.tryParse(_numberOfPeopleController.text);
                                  if (num != null && num > 0) _calculateAmount(num);
                                }
                              },
                              numberOfPeopleController: _numberOfPeopleController,
                              paymentType: _paymentType,
                              onPaymentTypeChanged: _onPaymentTypeChanged,
                              amountRiceController: _amountRiceController,
                              infaqController: _infaqController,
                              paymentDate: _paymentDate,
                              onSelectDate: _selectDate,
                              formatDate: _formatDate,
                              notesController: _notesController,
                            ),
                            
                            const SizedBox(height: 100), // Space for summary card
                          ],
                        ),
                      ),
                    ),
                  ),
                  
                  // Summary Card (Tokopedia style - fixed at bottom)
                  if (_paymentType == PaymentType.uang && _totalAmount > 0)
                    PaymentSummaryCard(
                      zakatAmount: _zakatAmount,
                      infaqAmount: _infaqAmount,
                      totalAmount: _totalAmount,
                      riceTypeName: _riceTypeName,
                      onSubmit: _submit,
                      isLoading: _isLoading,
                    )
                  else if (_paymentType == PaymentType.beras &&
                           double.tryParse(_amountRiceController.text) != null &&
                           double.tryParse(_amountRiceController.text)! > 0)
                    PaymentSummaryCard(
                      zakatAmount: 0.0,
                      infaqAmount: 0.0,
                      totalAmount: 0.0,
                      onSubmit: _submit,
                      isLoading: _isLoading,
                      isRice: true,
                      amountRice: double.tryParse(_amountRiceController.text) ?? 0.0,
                    ),
                ],
              ),
            ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingMedium,
        vertical: AppSizes.paddingSmall,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
      ),
      child: Text(
        title,
        style: AppTextStyles.heading3.copyWith(color: AppColors.primary),
      ),
    );
  }
}
