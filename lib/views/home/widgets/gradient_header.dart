import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/app_colors.dart';
import '../../../core/app_strings.dart';
import '../../../viewmodels/auth_viewmodel.dart';
import '../../widgets/avatar_image.dart';
import '../../widgets/transaction_widgets.dart';

class GradientHeader extends StatelessWidget {
  final double balance;
  final double totalIncome;
  final double totalExpense;

  const GradientHeader({
    super.key,
    required this.balance,
    required this.totalIncome,
    required this.totalExpense,
  });

  @override
  Widget build(BuildContext context) {
    final authVm = context.watch<AuthViewModel>();
    final fmt = NumberFormat('#,###', 'vi_VN');
    final topPadding = MediaQuery.of(context).padding.top;

    return SliverToBoxAdapter(
      child: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.mainGradient,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, topPadding + 20, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ── Top bar: avatar + greeting ──
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: AvatarImage(photoURL: authVm.photoURL, size: 44),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Xin chào 👋',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: AppColors.textOnGradient,
                          ),
                        ),
                        Text(
                          authVm.displayName,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // ── Số dư ──
              Text(
                AppStrings.balance,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: AppColors.textOnGradient,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${fmt.format(balance)}${AppStrings.currencyUnit}',
                style: GoogleFonts.poppins(
                  fontSize: 40,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 24),

              // ── Summary cards (glassmorphism) ──
              Row(
                children: [
                  SummaryCard(
                    label: AppStrings.totalIncome,
                    amount: totalIncome,
                    isIncome: true,
                  ),
                  const SizedBox(width: 12),
                  SummaryCard(
                    label: AppStrings.totalExpense,
                    amount: totalExpense,
                    isIncome: false,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
