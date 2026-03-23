import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/app_colors.dart';
import '../../../viewmodels/auth_viewmodel.dart';
import '../widgets/avatar_image.dart';
import '../profile/personal_info_screen.dart';
import 'widgets/profile_menu_item.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final authVm = context.watch<AuthViewModel>();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // ── Avatar với gradient ring ──
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.mainGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.gradientStart.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(3),
                child: Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  padding: const EdgeInsets.all(3),
                  child: AvatarImage(photoURL: authVm.photoURL, size: 94),
                ),
              ),
              const SizedBox(height: 16),

              Text(
                authVm.displayName,
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                authVm.email,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 32),

              // ── Menu items ──
              ProfileMenuItem(
                icon: Icons.account_circle_outlined,
                label: 'Thông tin cá nhân',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PersonalInfoScreen()),
                ),
              ),
              const SizedBox(height: 16),
              ProfileMenuItem(
                icon: Icons.logout_rounded,
                label: 'Đăng xuất',
                isDestructive: true,
                onTap: () async {
                  await context.read<AuthViewModel>().logout();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
