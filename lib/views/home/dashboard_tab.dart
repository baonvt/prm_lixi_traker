import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/app_colors.dart';
import '../../../core/app_strings.dart';
import '../../../viewmodels/transaction_viewmodel.dart';
import '../widgets/transaction_widgets.dart';
import 'widgets/gradient_header.dart';
import 'widgets/quick_stat_card.dart';

class DashboardTab extends StatelessWidget {
  final VoidCallback onViewAll;

  const DashboardTab({super.key, required this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionViewModel>(
      builder: (context, vm, _) {
        if (vm.isLoading) {
          return Container(
            decoration: const BoxDecoration(gradient: AppColors.mainGradient),
            child: const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          );
        }

        return CustomScrollView(
          slivers: [
            GradientHeader(
              balance: vm.balance,
              totalIncome: vm.totalIncome,
              totalExpense: vm.totalExpense,
            ),
            SliverToBoxAdapter(child: _buildQuickStats(vm)),
            SliverToBoxAdapter(child: _buildRecentHeader(context)),
            if (vm.recentTransactions.isEmpty)
              SliverToBoxAdapter(child: _buildEmptyState())
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => TransactionCard(
                    transaction: vm.recentTransactions[index],
                  ),
                  childCount: vm.recentTransactions.length > 4
                      ? 4
                      : vm.recentTransactions.length,
                ),
              ),
            const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
          ],
        );
      },
    );
  }

  Widget _buildQuickStats(TransactionViewModel vm) {
    final txCount = vm.transactions.length;
    final incomeCount = vm.transactions.where((t) => t.isIncome).length;
    final expenseCount = vm.transactions.where((t) => !t.isIncome).length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          QuickStatCard(
            icon: Icons.swap_vert_rounded,
            label: 'Giao dịch',
            value: '$txCount',
            color: AppColors.accent,
          ),
          const SizedBox(width: 12),
          QuickStatCard(
            icon: Icons.south_west_rounded,
            label: 'Đã nhận',
            value: '$incomeCount',
            color: AppColors.income,
          ),
          const SizedBox(width: 12),
          QuickStatCard(
            icon: Icons.north_east_rounded,
            label: 'Đã cho',
            value: '$expenseCount',
            color: AppColors.expense,
          ),
        ],
      ),
    );
  }

  Widget _buildRecentHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            AppStrings.recentTransactions,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          GestureDetector(
            onTap: onViewAll,
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Tất cả',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.accent,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              size: 40,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            AppStrings.noData,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            AppStrings.noDataHint,
            style: GoogleFonts.poppins(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
