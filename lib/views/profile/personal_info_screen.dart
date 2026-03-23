import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../widgets/avatar_image.dart';
import 'widgets/info_row.dart';
import 'widgets/action_row.dart';
import 'widgets/change_password_dialog.dart';

class PersonalInfoScreen extends StatelessWidget {
  const PersonalInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authVm = context.watch<AuthViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Thông tin cá nhân',
          style: GoogleFonts.poppins(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            _buildAvatarSection(context, authVm),
            const SizedBox(height: 32),
            InfoRow(
              icon: Icons.person_outline,
              label: 'Họ và tên',
              value: authVm.displayName,
            ),
            const SizedBox(height: 16),
            InfoRow(
              icon: Icons.email_outlined,
              label: 'Email',
              value: authVm.email,
            ),
            const SizedBox(height: 32),
            ActionRow(
              icon: Icons.lock_outline,
              label: 'Đổi mật khẩu',
              onTap: () => showChangePasswordDialog(context, authVm),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarSection(BuildContext context, AuthViewModel authVm) {
    return Center(
      child: Stack(
        children: [
          Container(
            width: 120,
            height: 120,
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
            padding: const EdgeInsets.all(4),
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              padding: const EdgeInsets.all(4),
              child: AvatarImage(photoURL: authVm.photoURL, size: 112),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: _PickAvatarButton(authVm: authVm),
          ),
        ],
      ),
    );
  }
}

class _PickAvatarButton extends StatelessWidget {
  final AuthViewModel authVm;

  const _PickAvatarButton({required this.authVm});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _pickAvatar(context),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.background, width: 3),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(
          Icons.camera_alt_rounded,
          color: AppColors.accent,
          size: 20,
        ),
      ),
    );
  }

  Future<void> _pickAvatar(BuildContext context) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    final success = await authVm.updateProfilePhoto(File(image.path));

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Cập nhật avatar thành công!'
              : (authVm.errorMessage ?? 'Lỗi cập nhật ảnh'),
        ),
      ),
    );
  }
}
