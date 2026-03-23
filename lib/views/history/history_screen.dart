import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/app_colors.dart';
import '../../core/app_strings.dart';
import '../../data/models/transaction_model.dart';
import '../../viewmodels/transaction_viewmodel.dart';
import '../widgets/transaction_widgets.dart';
import '../transaction/add_transaction_screen.dart';

/// Màn hình Lịch sử & Thống kê giao dịch
/// 2 tab: Thống kê (tổng hợp) và Lịch sử (danh sách)
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.historyTitle),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.textOnPrimary,
          labelColor: AppColors.textOnPrimary,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: AppStrings.statistics),
            Tab(text: AppStrings.history),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _StatisticsTab(),
          _HistoryListTab(),
        ],
      ),
    );
  }
}

// ── Tab Thống kê ─────────────────────────────────

class _StatisticsTab extends StatelessWidget {
  const _StatisticsTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionViewModel>(
      builder: (context, vm, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Thẻ tổng hợp
              Row(
                children: [
                  SummaryCard(
                    label: 'Tổng thu nhập',
                    amount: vm.totalIncome,
                    isIncome: true,
                    subtitle: '${vm.transactions.where((t) => t.isIncome).length} lần nhận',
                  ),
                  const SizedBox(width: 12),
                  SummaryCard(
                    label: 'Tổng chi tiêu',
                    amount: vm.totalExpense,
                    isIncome: false,
                    subtitle: '${vm.transactions.where((t) => !t.isIncome).length} lần cho',
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Thẻ số dư
              _BalanceCard(balance: vm.balance),
              const SizedBox(height: 16),

              // Biểu đồ thủ công bằng LinearProgressIndicator
              _SimpleChart(
                incomeRatio: vm.totalIncome == 0 && vm.totalExpense == 0
                    ? 0.5
                    : vm.totalIncome / (vm.totalIncome + vm.totalExpense),
              ),
              const SizedBox(height: 20),

              // ── NÚT XUẤT CSV ──
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: vm.transactions.isEmpty
                      ? null
                      : () => _exportCSV(context, vm),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.file_download_outlined,
                      color: AppColors.primary),
                  label: const Text(
                    'Xuất báo cáo CSV',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Tạo file CSV và chia sẻ
  Future<void> _exportCSV(
      BuildContext context, TransactionViewModel vm) async {
    try {
      final fmt = NumberFormat('#,###', 'vi_VN');
      final dateFmt = DateFormat('dd/MM/yyyy HH:mm');

      // Header CSV
      final buffer = StringBuffer();
      buffer.writeln('STT,Loại,Tên người,Số tiền,Ví,Ghi chú,Ngày');

      // Data rows
      for (var i = 0; i < vm.transactions.length; i++) {
        final tx = vm.transactions[i];
        final type = tx.isIncome ? 'Nhận' : 'Cho';
        final note = (tx.note ?? '').replaceAll(',', ';');
        final personName = tx.personName.replaceAll(',', ';');
        buffer.writeln(
          '${i + 1},$type,$personName,${fmt.format(tx.amount)},${tx.wallet},$note,${dateFmt.format(tx.date)}',
        );
      }

      // Thêm dòng tổng hợp
      buffer.writeln();
      buffer.writeln('Tổng nhận,,, ${fmt.format(vm.totalIncome)}đ,,,');
      buffer.writeln('Tổng cho,,, ${fmt.format(vm.totalExpense)}đ,,,');
      buffer.writeln('Số dư,,, ${fmt.format(vm.balance)}đ,,,');

      // Lưu file tạm
      final dir = await getTemporaryDirectory();
      final fileName =
          'lixi_bao_cao_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv';
      final file = File('${dir.path}/$fileName');
      await file.writeAsString(buffer.toString());

      // Chia sẻ file
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          subject: 'Báo cáo Lì Xì - ${DateFormat('dd/MM/yyyy').format(DateTime.now())}',
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi xuất CSV: $e'),
          backgroundColor: AppColors.expense,
        ),
      );
    }
  }
}

// ── Tab Lịch sử ──────────────────────────────────

class _HistoryListTab extends StatelessWidget {
  const _HistoryListTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionViewModel>(
      builder: (context, vm, _) {
        if (vm.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (vm.transactions.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset('assets/images/logo.png', width: 64, height: 64),
                const SizedBox(height: 12),
                const Text(AppStrings.noData,
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                const Text(AppStrings.noDataHint,
                    style: TextStyle(color: AppColors.textSecondary)),
              ],
            ),
          );
        }

        // Nhóm theo ngày
        final grouped = _groupByDate(vm.transactions);

        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 24),
          itemCount: grouped.length,
          itemBuilder: (context, i) {
            final entry = grouped.entries.elementAt(i);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header ngày
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
                  child: Text(
                    entry.key,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                // Danh sách giao dịch trong ngày
                ...entry.value.map((tx) => TransactionCard(
                      transaction: tx,
                      onTap: () => _openEdit(context, tx),
                      onDelete: () => _confirmDelete(context, tx, vm),
                    )),
              ],
            );
          },
        );
      },
    );
  }

  // Nhóm giao dịch theo ngày
  Map<String, List<TransactionModel>> _groupByDate(
      List<TransactionModel> list) {
    final map = <String, List<TransactionModel>>{};
    for (final tx in list) {
      final key = _dateKey(tx.date);
      map.putIfAbsent(key, () => []).add(tx);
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
      MaterialPageRoute(
        builder: (_) => AddTransactionScreen(edit: tx),
      ),
    );
  }

  void _confirmDelete(
      BuildContext context, TransactionModel tx, TransactionViewModel vm) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(AppStrings.deleteConfirm),
        content: Text('Xóa giao dịch "${tx.personName}"?'),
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
                const SnackBar(
                  content: Text(AppStrings.deleteSuccess),
                  backgroundColor: AppColors.expense,
                ),
              );
            },
            child: const Text(AppStrings.delete,
                style: TextStyle(color: AppColors.expense)),
          ),
        ],
      ),
    );
  }
}

// ── Widget thẻ số dư ─────────────────────────────

class _BalanceCard extends StatelessWidget {
  final double balance;
  const _BalanceCard({required this.balance});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,###', 'vi_VN');
    final isPositive = balance >= 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isPositive
              ? [AppColors.income, const Color(0xFF2E7D32)]
              : [AppColors.expense, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text('Số dư hiện tại',
              style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 8),
          Text(
            '${isPositive ? '+' : ''}${fmt.format(balance)}đ',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Biểu đồ đơn giản ─────────────────────────────

class _SimpleChart extends StatelessWidget {
  final double incomeRatio; // 0.0 -> 1.0

  const _SimpleChart({required this.incomeRatio});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            AppStrings.chart,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 20),

          // Thanh tỷ lệ nhận / cho
          Row(
            children: [
              Expanded(
                flex: (incomeRatio * 100).round().clamp(1, 99),
                child: Container(
                  height: 32,
                  decoration: const BoxDecoration(
                    color: AppColors.income,
                    borderRadius: BorderRadius.horizontal(
                        left: Radius.circular(8)),
                  ),
                  alignment: Alignment.center,
                  child: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4),
                      child: Text('Nhận',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: ((1 - incomeRatio) * 100).round().clamp(1, 99),
                child: Container(
                  height: 32,
                  decoration: const BoxDecoration(
                    color: AppColors.expense,
                    borderRadius: BorderRadius.horizontal(
                        right: Radius.circular(8)),
                  ),
                  alignment: Alignment.center,
                  child: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4),
                      child: Text('Cho',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                const CircleAvatar(
                    radius: 5, backgroundColor: AppColors.income),
                const SizedBox(width: 4),
                Text('Nhận ${(incomeRatio * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
              ]),
              Row(children: [
                const CircleAvatar(
                    radius: 5, backgroundColor: AppColors.expense),
                const SizedBox(width: 4),
                Text('Cho ${((1 - incomeRatio) * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
              ]),
            ],
          ),
        ],
      ),
    );
  }
}
