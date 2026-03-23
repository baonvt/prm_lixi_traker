import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../core/app_colors.dart';
import '../../../core/app_constants.dart';
import '../../../data/models/transaction_model.dart';

/// Phân loại người thân theo nhóm gộp (Ông bà, Bố mẹ, Họ hàng...)
/// Có thể expand để xem chi tiết từng người trong nhóm
class RelationStatSection extends StatefulWidget {
  /// Danh sách giao dịch đã được filter sẵn
  final List<TransactionModel> transactions;

  const RelationStatSection({super.key, required this.transactions});

  @override
  State<RelationStatSection> createState() => _RelationStatSectionState();
}

class _RelationStatSectionState extends State<RelationStatSection> {
  final Set<String> _expanded = {};

  // ── Tính toán ────────────────────────────────────────────

  /// Tổng theo nhóm: {'Ông bà': {income: x, expense: y}}
  Map<String, _GroupStat> _computeGroups() {
    final result = <String, _GroupStat>{};

    for (final entry in AppConstants.relationGroups.entries) {
      final groupName = entry.key;
      final relations = entry.value;

      // Lọc giao dịch thuộc nhóm này
      final txInGroup = widget.transactions
          .where((t) => relations.contains(t.relation))
          .toList();

      if (txInGroup.isEmpty) continue;

      final income = txInGroup
          .where((t) => t.isIncome)
          .fold(0.0, (s, t) => s + t.amount);
      final expense = txInGroup
          .where((t) => !t.isIncome)
          .fold(0.0, (s, t) => s + t.amount);

      // Chi tiết theo từng relation trong nhóm
      final details = <String, _RelationDetail>{};
      for (final r in relations) {
        final txR = txInGroup.where((t) => t.relation == r).toList();
        if (txR.isEmpty) continue;
        final rIncome = txR
            .where((t) => t.isIncome)
            .fold(0.0, (s, t) => s + t.amount);
        final rExpense = txR
            .where((t) => !t.isIncome)
            .fold(0.0, (s, t) => s + t.amount);

        // Chi tiết từng người trong relation
        final persons = <String, _PersonDetail>{};
        for (final tx in txR) {
          final name = tx.personName;
          final p = persons[name] ?? _PersonDetail(name: name);
          persons[name] = tx.isIncome
              ? p.copyWith(income: p.income + tx.amount)
              : p.copyWith(expense: p.expense + tx.amount);
        }

        details[r] = _RelationDetail(
          relation: r,
          income: rIncome,
          expense: rExpense,
          persons: persons.values.toList()
            ..sort(
              (a, b) => (b.income + b.expense).compareTo(a.income + a.expense),
            ),
        );
      }

      result[groupName] = _GroupStat(
        name: groupName,
        income: income,
        expense: expense,
        details: details,
      );
    }

    // Sắp xếp nhóm theo tổng giảm dần
    return Map.fromEntries(
      result.entries.toList()..sort(
        (a, b) => (b.value.income + b.value.expense).compareTo(
          a.value.income + a.value.expense,
        ),
      ),
    );
  }

  // ── Icon nhóm ────────────────────────────────────────────

  IconData _groupIcon(String name) {
    switch (name) {
      case 'Ông bà':
        return Icons.elderly_rounded;
      case 'Bố mẹ':
        return Icons.family_restroom_rounded;
      case 'Họ hàng':
        return Icons.people_alt_rounded;
      default:
        return Icons.groups_rounded;
    }
  }

  Color _groupColor(String name) {
    switch (name) {
      case 'Ông bà':
        return const Color(0xFF8B5CF6); // tím
      case 'Bố mẹ':
        return const Color(0xFF3B82F6); // xanh dương
      case 'Họ hàng':
        return const Color(0xFF10B981); // xanh lá
      default:
        return const Color(0xFFF59E0B); // vàng
    }
  }

  @override
  Widget build(BuildContext context) {
    final groups = _computeGroups();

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
            children: [
              Text(
                'Phân loại người thân',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                '${groups.length} nhóm',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.textHint,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Nhấn vào nhóm để xem chi tiết',
            style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textHint),
          ),
          const SizedBox(height: 16),

          if (groups.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Chưa có dữ liệu',
                  style: GoogleFonts.poppins(color: AppColors.textHint),
                ),
              ),
            )
          else
            ...groups.entries.map(
              (e) => _GroupCard(
                group: e.value,
                color: _groupColor(e.key),
                icon: _groupIcon(e.key),
                isExpanded: _expanded.contains(e.key),
                onToggle: () => setState(() {
                  if (_expanded.contains(e.key)) {
                    _expanded.remove(e.key);
                  } else {
                    _expanded.add(e.key);
                  }
                }),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Card mỗi nhóm ──────────────────────────────────────────

class _GroupCard extends StatelessWidget {
  final _GroupStat group;
  final Color color;
  final IconData icon;
  final bool isExpanded;
  final VoidCallback onToggle;

  const _GroupCard({
    required this.group,
    required this.color,
    required this.icon,
    required this.isExpanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,###', 'vi_VN');

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        children: [
          // ── Header nhóm (tap để expand) ──
          GestureDetector(
            onTap: onToggle,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isExpanded
                      ? color.withValues(alpha: 0.4)
                      : color.withValues(alpha: 0.15),
                  width: isExpanded ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  // Icon nhóm
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: color, size: 18),
                  ),
                  const SizedBox(width: 10),

                  // Tên nhóm + relation count
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          group.name,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '${group.details.length} loại quan hệ',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Tổng + chevron
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (group.income > 0)
                        Text(
                          '↓ ${fmt.format(group.income)}đ',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.income,
                          ),
                        ),
                      if (group.expense > 0)
                        Text(
                          '↑ ${fmt.format(group.expense)}đ',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.expense,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 6),
                  AnimatedRotation(
                    duration: const Duration(milliseconds: 200),
                    turns: isExpanded ? 0.5 : 0,
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: color,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Chi tiết (khi expand) ──
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 250),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: const SizedBox.shrink(),
            secondChild: Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: group.details.values.map((detail) {
                  return _RelationDetailTile(
                    detail: detail,
                    color: color,
                    fmt: fmt,
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Chi tiết từng relation bên trong nhóm ──────────────────

class _RelationDetailTile extends StatelessWidget {
  final _RelationDetail detail;
  final Color color;
  final NumberFormat fmt;

  const _RelationDetailTile({
    required this.detail,
    required this.color,
    required this.fmt,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tên relation
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text(
                detail.relation,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              if (detail.income > 0)
                Text(
                  '${fmt.format(detail.income)}đ',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.income,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              if (detail.income > 0 && detail.expense > 0) const Text(' / '),
              if (detail.expense > 0)
                Text(
                  '${fmt.format(detail.expense)}đ',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.expense,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),

          // Danh sách từng người
          ...detail.persons.map(
            (p) => Padding(
              padding: const EdgeInsets.only(left: 18, top: 4, bottom: 0),
              child: Row(
                children: [
                  const Icon(
                    Icons.person_outline,
                    size: 13,
                    color: AppColors.textHint,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      p.name,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  if (p.income > 0)
                    Text(
                      '↓${fmt.format(p.income)}đ',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppColors.income,
                      ),
                    ),
                  if (p.income > 0 && p.expense > 0) const SizedBox(width: 4),
                  if (p.expense > 0)
                    Text(
                      '↑${fmt.format(p.expense)}đ',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppColors.expense,
                      ),
                    ),
                ],
              ),
            ),
          ),

          if (detail != detail) // spacer between relations
            const Divider(height: 12),
        ],
      ),
    );
  }
}

// ── Data classes ──────────────────────────────────────────

class _GroupStat {
  final String name;
  final double income;
  final double expense;
  final Map<String, _RelationDetail> details;

  const _GroupStat({
    required this.name,
    required this.income,
    required this.expense,
    required this.details,
  });
}

class _RelationDetail {
  final String relation;
  final double income;
  final double expense;
  final List<_PersonDetail> persons;

  const _RelationDetail({
    required this.relation,
    required this.income,
    required this.expense,
    required this.persons,
  });
}

class _PersonDetail {
  final String name;
  final double income;
  final double expense;

  const _PersonDetail({required this.name, this.income = 0, this.expense = 0});

  _PersonDetail copyWith({double? income, double? expense}) => _PersonDetail(
    name: name,
    income: income ?? this.income,
    expense: expense ?? this.expense,
  );
}
