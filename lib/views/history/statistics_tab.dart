import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/app_colors.dart';
import '../../../data/models/transaction_model.dart';
import '../../../viewmodels/transaction_viewmodel.dart';
import 'widgets/balance_card.dart';
import 'widgets/stat_summary_card.dart';
import 'widgets/simple_chart.dart';
import 'widgets/relation_stat_section.dart';
import 'widgets/daily_stat_chart.dart';
import 'widgets/date_filter_bar.dart';
import '../widgets/transaction_widgets.dart';

class StatisticsTab extends StatefulWidget {
  const StatisticsTab({super.key});

  @override
  State<StatisticsTab> createState() => _StatisticsTabState();
}

class _StatisticsTabState extends State<StatisticsTab> {
  DateFilterOption _filter = DateFilterOption.all;
  DateTimeRange? _customRange;

  // ── Lọc giao dịch theo khoảng thời gian ────────────────

  List<TransactionModel> _applyFilter(List<TransactionModel> all) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    switch (_filter) {
      case DateFilterOption.today:
        return all.where((t) => _sameDay(t.date, today)).toList();

      case DateFilterOption.week:
        final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
        return all.where((t) => !t.date.isBefore(startOfWeek)).toList();

      case DateFilterOption.month:
        return all
            .where((t) => t.date.year == now.year && t.date.month == now.month)
            .toList();

      case DateFilterOption.custom:
        if (_customRange == null) return all;
        final end = DateTime(
          _customRange!.end.year,
          _customRange!.end.month,
          _customRange!.end.day,
          23,
          59,
          59,
        );
        return all
            .where(
              (t) =>
                  !t.date.isBefore(_customRange!.start) && !t.date.isAfter(end),
            )
            .toList();

      case DateFilterOption.all:
        return all;
    }
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> _pickCustomRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      initialDateRange:
          _customRange ??
          DateTimeRange(start: now.subtract(const Duration(days: 6)), end: now),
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

  // ── Tính toán lại từ danh sách đã lọc ──────────────────

  double _totalIncome(List<TransactionModel> list) =>
      list.where((t) => t.isIncome).fold(0, (s, t) => s + t.amount);

  double _totalExpense(List<TransactionModel> list) =>
      list.where((t) => !t.isIncome).fold(0, (s, t) => s + t.amount);

  List<DailyStat> _dailyStats(List<TransactionModel> list) {
    final map = <String, DailyStat>{};
    for (final t in list) {
      final key = DateFormat('dd/MM').format(t.date);
      final cur = map[key] ?? DailyStat(date: t.date, key: key);
      map[key] = t.isIncome
          ? cur.copyWith(income: cur.income + t.amount)
          : cur.copyWith(expense: cur.expense + t.amount);
    }
    return map.values.toList()..sort((a, b) => a.date.compareTo(b.date));
  }

  // ── Label khoảng thời gian đang chọn ───────────────────

  String get _rangeLabel {
    switch (_filter) {
      case DateFilterOption.today:
        return 'Hôm nay';
      case DateFilterOption.week:
        return 'Tuần này';
      case DateFilterOption.month:
        return 'Tháng ${DateTime.now().month}/${DateTime.now().year}';
      case DateFilterOption.all:
        return 'Toàn bộ';
      case DateFilterOption.custom:
        if (_customRange == null) return 'Tùy chọn';
        final fmt = DateFormat('dd/MM');
        return '${fmt.format(_customRange!.start)} – ${fmt.format(_customRange!.end)}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionViewModel>(
      builder: (context, vm, _) {
        final filtered = _applyFilter(vm.transactions);
        final income = _totalIncome(filtered);
        final expense = _totalExpense(filtered);
        final balance = income - expense;
        final daily = _dailyStats(filtered);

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

            // ── Nhãn khoảng thời gian ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 13,
                    color: AppColors.textHint,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Thống kê: $_rangeLabel',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.textHint,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${filtered.length} giao dịch',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.textHint,
                    ),
                  ),
                ],
              ),
            ),

            // ── Nội dung cuộn ──
            Expanded(
              child: filtered.isEmpty
                  ? _buildEmptyState()
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                      child: Column(
                        children: [
                          // ── Số dư ──
                          BalanceCard(balance: balance),
                          const SizedBox(height: 16),

                          // ── Tổng nhận / cho ──
                          Row(
                            children: [
                              StatSummaryCard(
                                label: 'Tổng thu nhập',
                                amount: income,
                                count: filtered.where((t) => t.isIncome).length,
                                isIncome: true,
                              ),
                              const SizedBox(width: 12),
                              StatSummaryCard(
                                label: 'Tổng chi tiêu',
                                amount: expense,
                                count: filtered
                                    .where((t) => !t.isIncome)
                                    .length,
                                isIncome: false,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // ── Biểu đồ tỷ lệ ──
                          SimpleChart(
                            incomeRatio: income == 0 && expense == 0
                                ? 0.5
                                : income / (income + expense),
                          ),
                          const SizedBox(height: 16),

                          // ── Thống kê theo ngày ──
                          if (daily.isNotEmpty) DailyStatChart(allStats: daily),
                          if (daily.isNotEmpty) const SizedBox(height: 16),

                          // ── Phân loại quan hệ ──
                          RelationStatSection(transactions: filtered),
                          const SizedBox(height: 20),

                          // ── Xuất CSV ──
                          GradientButton(
                            label: 'Xuất báo cáo CSV',
                            icon: Icons.file_download_outlined,
                            onPressed: filtered.isEmpty
                                ? null
                                : () => _exportCSV(
                                    context,
                                    filtered,
                                    income,
                                    expense,
                                    balance,
                                  ),
                          ),
                          const SizedBox(height: 12),

                          // ── Reset data ──
                          _buildResetButton(context, vm),
                        ],
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }

  // ── Empty state ─────────────────────────────────────────

  Widget _buildEmptyState() {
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
            child: const Icon(
              Icons.bar_chart_rounded,
              size: 36,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Không có dữ liệu',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Thử chọn khoảng thời gian khác',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // ── Reset button ────────────────────────────────────────

  Widget _buildResetButton(BuildContext context, TransactionViewModel vm) {
    return Container(
      width: double.infinity,
      height: 48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: AppColors.expense, width: 1.5),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(50),
        child: InkWell(
          borderRadius: BorderRadius.circular(50),
          onTap: () => _confirmReset(context, vm),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.delete_sweep_outlined,
                  color: AppColors.expense,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Xóa toàn bộ dữ liệu',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.expense,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _confirmReset(BuildContext context, TransactionViewModel vm) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          '⚠️ Xóa toàn bộ dữ liệu?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        content: Text(
          'Tất cả giao dịch sẽ bị xóa vĩnh viễn.\nHành động này không thể hoàn tác!',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Hủy',
              style: GoogleFonts.poppins(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.expense,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              Navigator.pop(context);
              await vm.clearAll();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '🗑️ Đã xóa toàn bộ dữ liệu',
                      style: GoogleFonts.poppins(),
                    ),
                    backgroundColor: AppColors.expense,
                  ),
                );
              }
            },
            child: Text(
              'Xóa hết',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // ── Export CSV (Chuẩn Excel) ─────────────────────────────

  Future<void> _exportCSV(
    BuildContext context,
    List<TransactionModel> list,
    double income,
    double expense,
    double balance,
  ) async {
    try {
      final csvData = _buildCSV(list, income, expense, balance);

      final dir = await getTemporaryDirectory();
      final ts = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final fileName = 'LixiChecker_BaoCao_$ts.csv';
      final file = File('${dir.path}/$fileName');

      // Ghi file với UTF-8 BOM để Excel hiển thị đúng tiếng Việt
      await file.writeAsBytes([0xEF, 0xBB, 0xBF, ...utf8.encode(csvData)]);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'text/csv')],
          subject: 'LixiChecker | Báo cáo $_rangeLabel',
          text: 'Xuất báo cáo Lì Xì từ LixiChecker',
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi xuất báo cáo: $e'),
          backgroundColor: AppColors.expense,
        ),
      );
    }
  }

  String _buildCSV(
    List<TransactionModel> list,
    double income,
    double expense,
    double balance,
  ) {
    final dateFmt = DateFormat('dd/MM/yyyy HH:mm');
    final buf = StringBuffer();

    // Dùng helper để escape chuỗi CSV (chống lỗi dấy phẩy trong nội dung)
    String esc(String s) {
      if (s.contains(',') || s.contains('"') || s.contains('\n')) {
        return '"${s.replaceAll('"', '""')}"';
      }
      return s;
    }

    // ── CHI TIẾT GIAO DỊCH ──
    buf.writeln('STT,Ngày giờ,Loại,Tên người,Quan hệ,Số tiền,Ví,Ghi chú');

    for (var i = 0; i < list.length; i++) {
      final tx = list[i];
      final type = tx.isIncome ? 'Nhận' : 'Cho';
      final note = tx.note ?? '';

      buf.writeln(
        '${i + 1},'
        '${dateFmt.format(tx.date)},'
        '$type,'
        '${esc(tx.personName)},'
        '${esc(tx.relation)},'
        '${tx.amount.toInt()},'
        '${esc(tx.wallet)},'
        '${esc(note)}',
      );
    }

    return buf.toString();
  }
}
