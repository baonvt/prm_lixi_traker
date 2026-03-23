import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/app_colors.dart';
import '../../../core/app_strings.dart';

class SimpleChart extends StatelessWidget {
  final double incomeRatio;

  const SimpleChart({super.key, required this.incomeRatio});

  @override
  Widget build(BuildContext context) {
    final incomePercent = (incomeRatio * 100).toStringAsFixed(0);
    final expensePercent = ((1 - incomeRatio) * 100).toStringAsFixed(0);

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
          Text(
            AppStrings.chart,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 24),

          // ── Phần trăm lớn ──
          Center(
            child: Text(
              '$incomePercent%',
              style: GoogleFonts.poppins(
                fontSize: 64,
                fontWeight: FontWeight.w800,
                color: AppColors.income,
                height: 1,
              ),
            ),
          ),
          Center(
            child: Text(
              'tỷ lệ thu nhập',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // ── Progress bar ──
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Row(
              children: [
                Expanded(
                  flex: (incomeRatio * 100).round().clamp(1, 99),
                  child: Container(
                    height: 12,
                    decoration: const BoxDecoration(
                      gradient: AppColors.incomeGradient,
                    ),
                  ),
                ),
                Expanded(
                  flex: ((1 - incomeRatio) * 100).round().clamp(1, 99),
                  child: Container(
                    height: 12,
                    decoration: const BoxDecoration(
                      gradient: AppColors.expenseGradient,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Legend ──
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _LegendItem(
                color: AppColors.income,
                label: 'Nhận $incomePercent%',
              ),
              _LegendItem(
                color: AppColors.expense,
                label: 'Cho $expensePercent%',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
