import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../core/app_constants.dart';
import '../../core/app_strings.dart';
import '../../data/models/transaction_model.dart';
import '../../viewmodels/transaction_viewmodel.dart';
import '../widgets/transaction_widgets.dart';
import 'widgets/type_button.dart';

/// Màn hình Nhập / Chỉnh sửa giao dịch
class AddTransactionScreen extends StatefulWidget {
  final bool isTab;
  final TransactionModel? edit;

  const AddTransactionScreen({super.key, this.isTab = false, this.edit});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _personCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  bool _isIncome = true;
  String _wallet = AppStrings.walletMain;
  String _relation = AppConstants.relations.first;
  DateTime _date = DateTime.now();

  final List<String> _wallets = [
    AppStrings.walletMain,
    AppStrings.walletCash,
    AppStrings.walletCard,
  ];

  @override
  void initState() {
    super.initState();
    final tx = widget.edit;
    if (tx != null) {
      _personCtrl.text = tx.personName;
      _amountCtrl.text = tx.amount.toStringAsFixed(0);
      _noteCtrl.text = tx.note ?? '';
      _isIncome = tx.isIncome;
      _wallet = tx.wallet;
      _relation = tx.relation;
      _date = tx.date;
    }
  }

  @override
  void dispose() {
    _personCtrl.dispose();
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<TransactionViewModel>(
          builder: (context, vm, _) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeaderSection(),
                    const SizedBox(height: 24),

                    // ── Loại giao dịch ──
                    _buildTypeSelector(),
                    const SizedBox(height: 24),

                    // ── Số tiền ──
                    _buildSectionLabel(AppStrings.amount),
                    _buildAmountField(),
                    const SizedBox(height: 20),

                    // ── Tên người & Quan hệ ──
                    _buildPersonAndRelationRow(),
                    const SizedBox(height: 20),

                    // ── Ví & Ngày ──
                    _buildWalletDateRow(),
                    const SizedBox(height: 20),

                    // ── Ghi chú ──
                    _buildSectionLabel('${AppStrings.note} (tuỳ chọn)'),
                    _buildNoteField(),
                    const SizedBox(height: 36),

                    // ── Nút lưu ──
                    GradientButton(
                      label: widget.edit == null
                          ? AppStrings.save
                          : 'Cập nhật giao dịch',
                      icon: Icons.save_outlined,
                      isLoading: vm.isLoading,
                      onPressed: vm.isLoading ? null : _handleSave,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ── Header ──────────────────────────────────────────────

  Widget _buildHeaderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!widget.isTab)
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios_rounded),
          ),
        if (widget.isTab) const SizedBox(height: 8),
        Text(
          widget.edit == null
              ? AppStrings.addTransaction
              : 'Chỉnh sửa giao dịch',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  // ── Type selector ────────────────────────────────────────

  Widget _buildTypeSelector() {
    return Row(
      children: [
        Expanded(
          child: TypeButton(
            label: AppStrings.received,
            icon: Icons.south_west_rounded,
            isSelected: _isIncome,
            isIncome: true,
            onTap: () => setState(() => _isIncome = true),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TypeButton(
            label: AppStrings.given,
            icon: Icons.north_east_rounded,
            isSelected: !_isIncome,
            isIncome: false,
            onTap: () => setState(() => _isIncome = false),
          ),
        ),
      ],
    );
  }

  // ── Form fields ──────────────────────────────────────────

  Widget _buildAmountField() {
    return TextFormField(
      controller: _amountCtrl,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: AppStrings.amountHint,
        prefixIcon: Container(
          width: 48,
          alignment: Alignment.center,
          child: Text(
            '₫',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: AppColors.accent,
            ),
          ),
        ),
      ),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return AppStrings.fieldRequired;
        if (int.tryParse(v) == null) return AppStrings.invalidAmount;
        return null;
      },
    );
  }

  /// Tên người + Dropdown quan hệ (2 cột)
  Widget _buildPersonAndRelationRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Cột Tên người
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionLabel('Tên / Biệt danh'),
              TextFormField(
                controller: _personCtrl,
                decoration: const InputDecoration(
                  hintText: 'VD: Ông Khuong, Cô Thu...',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                validator: (v) => v == null || v.trim().isEmpty
                    ? AppStrings.fieldRequired
                    : null,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // Cột Quan hệ
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionLabel('Quan hệ'),
              DropdownButtonFormField<String>(
                initialValue: _relation,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.people_outline),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                ),
                isExpanded: true,
                items: AppConstants.relations
                    .map(
                      (r) => DropdownMenuItem(
                        value: r,
                        child: Text(
                          r,
                          style: GoogleFonts.poppins(fontSize: 13),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _relation = v!),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWalletDateRow() {
    return Row(
      children: [
        // Ví
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionLabel(AppStrings.wallet),
              DropdownButtonFormField<String>(
                initialValue: _wallet,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
                items: _wallets
                    .map(
                      (w) => DropdownMenuItem(
                        value: w,
                        child: Text(
                          w,
                          style: GoogleFonts.poppins(fontSize: 13),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _wallet = v!),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // Ngày
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionLabel(AppStrings.date),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        color: AppColors.textSecondary,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${_date.day}/${_date.month}',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppColors.textPrimary,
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
    );
  }

  Widget _buildNoteField() {
    return TextFormField(
      controller: _noteCtrl,
      maxLines: 2,
      decoration: const InputDecoration(
        hintText: AppStrings.noteHint,
        prefixIcon: Icon(Icons.notes_outlined),
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  // ── Actions ──────────────────────────────────────────────

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    final tx = TransactionModel(
      id: widget.edit?.id,
      personName: _personCtrl.text.trim(),
      relation: _relation,
      amount: double.parse(_amountCtrl.text.trim()),
      isIncome: _isIncome,
      wallet: _wallet,
      note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
      date: _date,
    );

    final vm = context.read<TransactionViewModel>();
    if (widget.edit == null) {
      await vm.add(tx);
    } else {
      await vm.update(tx);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(vm.message ?? AppStrings.saveSuccess),
          backgroundColor: AppColors.income,
        ),
      );
      vm.clearMessage();
      if (!widget.isTab) Navigator.pop(context);
      if (widget.isTab) _resetForm();
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _personCtrl.clear();
    _amountCtrl.clear();
    _noteCtrl.clear();
    setState(() {
      _isIncome = true;
      _wallet = AppStrings.walletMain;
      _relation = AppConstants.relations.first;
      _date = DateTime.now();
    });
  }
}
