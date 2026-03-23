import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../core/app_strings.dart';
import '../../data/models/transaction_model.dart';
import '../../viewmodels/transaction_viewmodel.dart';

/// Màn hình Nhập giao dịch lì xì
/// Có thể dùng như màn hình đầy đủ hoặc tab trong HomeScreen
class AddTransactionScreen extends StatefulWidget {
  final bool isTab;               // true = tab, false = màn riêng
  final TransactionModel? edit;   // Nếu != null: chỉnh sửa giao dịch cũ

  const AddTransactionScreen({
    super.key,
    this.isTab = false,
    this.edit,
  });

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
  DateTime _date = DateTime.now();

  final List<String> _wallets = [
    AppStrings.walletMain,
    AppStrings.walletCash,
    AppStrings.walletCard,
  ];

  @override
  void initState() {
    super.initState();
    // Nếu đang sửa, điền dữ liệu sẵn
    if (widget.edit != null) {
      final tx = widget.edit!;
      _personCtrl.text = tx.personName;
      _amountCtrl.text = tx.amount.toStringAsFixed(0);
      _noteCtrl.text = tx.note ?? '';
      _isIncome = tx.isIncome;
      _wallet = tx.wallet;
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
      appBar: AppBar(
        title: Text(widget.edit == null
            ? AppStrings.addTransaction
            : 'Chỉnh sửa giao dịch'),
        automaticallyImplyLeading: !widget.isTab,
      ),
      body: Consumer<TransactionViewModel>(
        builder: (context, vm, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Chọn loại giao dịch ──────────
                  _buildTypeSelector(),
                  const SizedBox(height: 20),

                  // ── Số tiền ──────────────────────
                  _buildLabel(AppStrings.amount),
                  TextFormField(
                    controller: _amountCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      hintText: AppStrings.amountHint,
                      prefixIcon: const Icon(Icons.attach_money_rounded),
                      suffixText: AppStrings.currencyUnit,
                      suffixStyle: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return AppStrings.fieldRequired;
                      }
                      if (int.tryParse(v) == null) {
                        return AppStrings.invalidAmount;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // ── Tên người ────────────────────
                  _buildLabel(AppStrings.personName),
                  TextFormField(
                    controller: _personCtrl,
                    decoration: InputDecoration(
                      hintText: AppStrings.personNameHint,
                      prefixIcon: const Icon(Icons.person_outline),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? AppStrings.fieldRequired
                        : null,
                  ),
                  const SizedBox(height: 16),

                  // ── Ví ───────────────────────────
                  _buildLabel(AppStrings.wallet),
                  DropdownButtonFormField<String>(
                    value: _wallet,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                    ),
                    items: _wallets
                        .map((w) => DropdownMenuItem(value: w, child: Text(w)))
                        .toList(),
                    onChanged: (v) => setState(() => _wallet = v!),
                  ),
                  const SizedBox(height: 16),

                  // ── Ngày ─────────────────────────
                  _buildLabel(AppStrings.date),
                  InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined,
                              color: AppColors.textSecondary, size: 20),
                          const SizedBox(width: 12),
                          Text(
                            '${_date.day}/${_date.month}/${_date.year}  ${_date.hour.toString().padLeft(2, '0')}:${_date.minute.toString().padLeft(2, '0')}',
                            style: const TextStyle(
                                fontSize: 14, color: AppColors.textPrimary),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Ghi chú ──────────────────────
                  _buildLabel('${AppStrings.note} (tuỳ chọn)'),
                  TextFormField(
                    controller: _noteCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: AppStrings.noteHint,
                      prefixIcon: Icon(Icons.notes_outlined),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // ── Nút lưu ──────────────────────
                  ElevatedButton.icon(
                    onPressed: vm.isLoading ? null : _handleSave,
                    icon: vm.isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(widget.edit == null
                        ? AppStrings.save
                        : 'Cập nhật giao dịch'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Nút chọn loại (Nhận / Cho) ───────────────────
  Widget _buildTypeSelector() {
    return Row(
      children: [
        Expanded(
          child: _TypeButton(
            label: AppStrings.received,
            icon: Icons.arrow_downward_rounded,
            isSelected: _isIncome,
            isIncome: true,
            onTap: () => setState(() => _isIncome = true),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _TypeButton(
            label: AppStrings.given,
            icon: Icons.arrow_upward_rounded,
            isSelected: !_isIncome,
            isIncome: false,
            onTap: () => setState(() => _isIncome = false),
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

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
      // Reset form nếu là tab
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
      _date = DateTime.now();
    });
  }
}

// ── Nút chọn loại giao dịch ──────────────────────

class _TypeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final bool isIncome;
  final VoidCallback onTap;

  const _TypeButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.isIncome,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isIncome ? AppColors.income : AppColors.expense;
    final bgSelected = isIncome ? AppColors.incomeLight : AppColors.expenseLight;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? bgSelected : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? color : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? color : AppColors.textSecondary),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected ? color : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
