import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Cài đặt',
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
            _buildSettingSection(
              title: 'Hiển thị',
              items: [
                _buildSettingItem(
                  Icons.dark_mode_outlined,
                  'Chế độ tối',
                  trailing: Switch(
                    value: false,
                    onChanged: (v) {},
                    activeTrackColor: AppColors.accent,
                    activeThumbColor: Colors.white,
                  ),
                ),
                _buildSettingItem(
                  Icons.language_outlined,
                  'Ngôn ngữ',
                  trailing: Text(
                    'Tiếng Việt',
                    style: GoogleFonts.poppins(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildSettingSection(
              title: 'Bảo mật',
              items: [
                _buildSettingItem(Icons.lock_outline, 'Đổi mật khẩu'),
                _buildSettingItem(
                  Icons.fingerprint,
                  'Đăng nhập sinh trắc học',
                  trailing: Switch(
                    value: true,
                    onChanged: (v) {},
                    activeTrackColor: AppColors.accent,
                    activeThumbColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildSettingSection(
              title: 'Thông báo',
              items: [
                _buildSettingItem(
                  Icons.notifications_active_outlined,
                  'Thông báo đẩy',
                  trailing: Switch(
                    value: true,
                    onChanged: (v) {},
                    activeTrackColor: AppColors.accent,
                    activeThumbColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingSection({
    required String title,
    required List<Widget> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 12),
          child: Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(children: items),
        ),
      ],
    );
  }

  Widget _buildSettingItem(IconData icon, String label, {Widget? trailing}) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.accent, size: 20),
      ),
      title: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
      trailing:
          trailing ??
          const Icon(Icons.chevron_right, color: AppColors.textHint),
      onTap: trailing is Switch ? null : () {},
    );
  }
}
