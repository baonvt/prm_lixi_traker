import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/app_colors.dart';

/// Các tùy chọn lọc thời gian
enum DateFilterOption { all, today, week, month, custom }

extension DateFilterLabel on DateFilterOption {
  String get label {
    switch (this) {
      case DateFilterOption.today:
        return 'Hôm nay';
      case DateFilterOption.week:
        return 'Tuần này';
      case DateFilterOption.month:
        return 'Tháng này';
      case DateFilterOption.all:
        return 'Tất cả';
      case DateFilterOption.custom:
        return 'Tùy chọn';
    }
  }

  IconData get icon {
    switch (this) {
      case DateFilterOption.today:
        return Icons.today_rounded;
      case DateFilterOption.week:
        return Icons.view_week_rounded;
      case DateFilterOption.month:
        return Icons.calendar_month_rounded;
      case DateFilterOption.all:
        return Icons.all_inclusive_rounded;
      case DateFilterOption.custom:
        return Icons.date_range_rounded;
    }
  }
}

/// Thanh filter chip ngang cho Lịch sử và Thống kê
class DateFilterBar extends StatelessWidget {
  final DateFilterOption selected;
  final DateTimeRange? customRange;
  final ValueChanged<DateFilterOption> onChanged;

  const DateFilterBar({
    super.key,
    required this.selected,
    required this.onChanged,
    this.customRange,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      margin: const EdgeInsets.fromLTRB(0, 4, 0, 4),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          ...DateFilterOption.values.map(
            (opt) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _FilterChip(
                option: opt,
                isSelected: selected == opt,
                customRange: opt == DateFilterOption.custom
                    ? customRange
                    : null,
                onTap: () => onChanged(opt),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final DateFilterOption option;
  final bool isSelected;
  final DateTimeRange? customRange;
  final VoidCallback onTap;

  const _FilterChip({
    required this.option,
    required this.isSelected,
    required this.onTap,
    this.customRange,
  });

  String get _label {
    if (option == DateFilterOption.custom && customRange != null) {
      final fmt = DateFormat('dd/MM');
      return '${fmt.format(customRange!.start)} – ${fmt.format(customRange!.end)}';
    }
    return option.label;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.accent : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              option.icon,
              size: 14,
              color: isSelected ? Colors.white : AppColors.textSecondary,
            ),
            const SizedBox(width: 5),
            Text(
              _label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
