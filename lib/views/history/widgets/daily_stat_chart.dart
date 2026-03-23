import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../core/app_colors.dart';
import '../../../viewmodels/transaction_viewmodel.dart';

/// Biểu đồ thống kê theo ngày - nhận stats đã được filter từ ngoài vào
class DailyStatChart extends StatelessWidget {
  final List<DailyStat> allStats;

  const DailyStatChart({super.key, required this.allStats});

  @override
  Widget build(BuildContext context) {
    if (allStats.isEmpty) return const SizedBox.shrink();

    final maxVal = allStats
        .map((s) => [s.income, s.expense])
        .expand((e) => e)
        .fold(0.0, (a, b) => a > b ? a : b);

    final fmt = NumberFormat('#,###', 'vi_VN');
    final totalIncome = allStats.fold(0.0, (s, d) => s + d.income);
    final totalExpense = allStats.fold(0.0, (s, d) => s + d.expense);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ──
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Thống kê theo ngày',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '${allStats.length} ngày',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // ── Legend ──
          Row(
            children: [
              _Legend(color: AppColors.income, label: 'Nhận'),
              const SizedBox(width: 16),
              _Legend(color: AppColors.expense, label: 'Cho'),
            ],
          ),
          const SizedBox(height: 14),

          // ── Bar chart ──
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: allStats
                  .map((s) => _DayBar(stat: s, maxVal: maxVal))
                  .toList(),
            ),
          ),
          const SizedBox(height: 12),

          // ── Tổng kỳ ──
          const Divider(height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _SummaryItem(
                  label: 'Tổng nhận',
                  value: '${fmt.format(totalIncome)}đ',
                  color: AppColors.income,
                  icon: Icons.trending_down_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryItem(
                  label: 'Tổng cho',
                  value: '${fmt.format(totalExpense)}đ',
                  color: AppColors.expense,
                  icon: Icons.trending_up_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Child widgets ─────────────────────────────────────────

class _Legend extends StatelessWidget {
  final Color color;
  final String label;

  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _DayBar extends StatelessWidget {
  final DailyStat stat;
  final double maxVal;

  const _DayBar({required this.stat, required this.maxVal});

  @override
  Widget build(BuildContext context) {
    const barWidth = 22.0;
    const maxHeight = 80.0;
    final incomeH = maxVal > 0 ? (stat.income / maxVal * maxHeight) : 0.0;
    final expenseH = maxVal > 0 ? (stat.expense / maxVal * maxHeight) : 0.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _Bar(height: incomeH, color: AppColors.income, width: barWidth),
              const SizedBox(width: 2),
              _Bar(height: expenseH, color: AppColors.expense, width: barWidth),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            stat.key,
            style: GoogleFonts.poppins(
              fontSize: 10,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final double height;
  final Color color;
  final double width;

  const _Bar({required this.height, required this.color, required this.width});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height.clamp(4.0, 200.0),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _SummaryItem({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
