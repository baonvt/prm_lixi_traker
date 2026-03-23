import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/app_colors.dart';
import '../../../core/app_strings.dart';
import '../../../data/models/transaction_model.dart';
import '../../../viewmodels/transaction_viewmodel.dart';
import '../widgets/transaction_widgets.dart';
import '../transaction/add_transaction_screen.dart';
import 'widgets/date_filter_bar.dart';

/// Tab lịch sử với bộ lọc ngày
class HistoryListTab extends StatefulWidget {
  const HistoryListTab({super.key});

  @override
  State<HistoryListTab> createState() => _HistoryListTabState();
}

class _HistoryListTabState extends State<HistoryListTab> {
  DateFilterOption _filter = DateFilterOption.all;
  DateTimeRange? _customRange;

  // ── Lọc giao dịch theo filter ──────────────────────────

  List<TransactionModel> _applyFilter(List<TransactionModel> list) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    switch (_filter) {
      case DateFilterOption.today:
        return list.where((t) => _sameDay(t.date, today)).toList();
      case DateFilterOption.week:
        final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
        return list.where((t) => !t.date.isBefore(startOfWeek)).toList();
      case DateFilterOption.month:
        return list
            .where((t) => t.date.year == now.year && t.date.month == now.month)
            .toList();
      case DateFilterOption.custom:
        if (_customRange == null) return list;
        final start = _customRange!.start;
        final end = DateTime(
          _customRange!.end.year,
          _customRange!.end.month,
          _customRange!.end.day,
          23,
          59,
          59,
        );
        return list
            .where((t) => !t.date.isBefore(start) && !t.date.isAfter(end))
            .toList();
      case DateFilterOption.all:
        return list;
    }
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  // ── Pick custom date range ──────────────────────────────

  Future<void> _pickCustomRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      initialDateRange:
          _customRange ??
          DateTimeRange(start: now.subtract(const Duration(days: 7)), end: now),
      locale: const Locale('vi'),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.light(
            primary: AppColors.accent,
            onPrimary: Colors.white,
            surface: AppColors.surface,
          ),
        ),
        child: child!,
      ),
    );

    if (picked != null) {
      setState(() {
        _customRange = picked;
        _filter = DateFilterOption.custom;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionViewModel>(
      builder: (context, vm, _) {
        if (vm.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final filtered = _applyFilter(vm.transactions);

        return Column(
          children: [
            // ── Filter bar ──
            DateFilterBar(
              selected: _filter,
              customRange: _customRange,
              onChanged: (opt) {
                if (opt == DateFilterOption.custom) {
                  _pickCustomRange();
                } else {
                  setState(() {
                    _filter = opt;
                    _customRange = null;
                  });
                }
              },
            ),

            // ── Kết quả ──
            Expanded(
              child: filtered.isEmpty
                  ? _buildEmptyState(_filter != DateFilterOption.all)
                  : _buildList(context, filtered, vm),
            ),
          ],
        );
      },
    );
  }

  Widget _buildList(
    BuildContext context,
    List<TransactionModel> list,
    TransactionViewModel vm,
  ) {
    final grouped = _groupByDate(list);

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: grouped.length,
      itemBuilder: (context, i) {
        final entry = grouped.entries.elementAt(i);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
              child: Text(
                entry.key,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            ...entry.value.map(
              (tx) => TransactionCard(
                transaction: tx,
                onTap: () => _openEdit(context, tx),
                onDelete: () => _confirmDelete(context, tx, vm),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState(bool isFiltered) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isFiltered
                  ? Icons.filter_list_off_rounded
                  : Icons.receipt_long_outlined,
              size: 36,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isFiltered ? 'Không có giao dịch' : AppStrings.noData,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isFiltered
                ? 'Thử chọn khoảng thời gian khác'
                : AppStrings.noDataHint,
            style: GoogleFonts.poppins(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────

  Map<String, List<TransactionModel>> _groupByDate(
    List<TransactionModel> list,
  ) {
    final map = <String, List<TransactionModel>>{};
    for (final tx in list) {
      map.putIfAbsent(_dateKey(tx.date), () => []).add(tx);
    }
    return map;
  }

  String _dateKey(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final txDay = DateTime(date.year, date.month, date.day);
    final diff = today.difference(txDay).inDays;
    if (diff == 0) return 'Hôm nay, ${DateFormat('d MMMM', 'vi').format(date)}';
    if (diff == 1) return 'Hôm qua, ${DateFormat('d MMMM', 'vi').format(date)}';
    return DateFormat('EEEE, d MMMM yyyy', 'vi').format(date);
  }

  void _openEdit(BuildContext context, TransactionModel tx) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddTransactionScreen(edit: tx)),
    );
  }

  void _confirmDelete(
    BuildContext context,
    TransactionModel tx,
    TransactionViewModel vm,
  ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          AppStrings.deleteConfirm,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Xóa giao dịch "${tx.personName}"?',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () {
              vm.delete(tx.id!);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(AppStrings.deleteSuccess),
                  backgroundColor: AppColors.expense,
                ),
              );
            },
            child: Text(
              AppStrings.delete,
              style: GoogleFonts.poppins(color: AppColors.expense),
            ),
          ),
        ],
      ),
    );
  }
}
