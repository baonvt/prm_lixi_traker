import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/app_colors.dart';
import '../../../viewmodels/auth_viewmodel.dart';

/// Hiển thị dialog đổi mật khẩu.
void showChangePasswordDialog(BuildContext context, AuthViewModel authVm) {
  final curPassCtrl = TextEditingController();
  final newPassCtrl = TextEditingController();
  final formKey = GlobalKey<FormState>();

  showDialog(
    context: context,
    builder: (ctx) => _ChangePasswordDialog(
      curPassCtrl: curPassCtrl,
      newPassCtrl: newPassCtrl,
      formKey: formKey,
      authVm: authVm,
      parentContext: context,
    ),
  );
}

class _ChangePasswordDialog extends StatelessWidget {
  final TextEditingController curPassCtrl;
  final TextEditingController newPassCtrl;
  final GlobalKey<FormState> formKey;
  final AuthViewModel authVm;
  final BuildContext parentContext;

  const _ChangePasswordDialog({
    required this.curPassCtrl,
    required this.newPassCtrl,
    required this.formKey,
    required this.authVm,
    required this.parentContext,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Đổi mật khẩu',
        style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 18),
      ),
      content: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: curPassCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Mật khẩu hiện tại'),
              validator: (v) =>
                  v!.isEmpty ? 'Vui lòng nhập mật khẩu hiện tại' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: newPassCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Mật khẩu mới'),
              validator: (v) =>
                  v!.length < 6 ? 'Mật khẩu mới phải từ 6 ký tự' : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Hủy',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
          onPressed: () => _submit(context),
          child: const Text('Cập nhật', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Future<void> _submit(BuildContext dialogContext) async {
    if (!formKey.currentState!.validate()) return;

    final cur = curPassCtrl.text;
    final neo = newPassCtrl.text;
    Navigator.pop(dialogContext);

    final success = await authVm.changePassword(cur, neo);

    if (!parentContext.mounted) return;
    ScaffoldMessenger.of(parentContext).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Đổi mật khẩu thành công!'
              : (authVm.errorMessage ?? 'Lỗi đổi mật khẩu'),
        ),
      ),
    );
  }
}
