import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../core/app_strings.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../core/utils/toast_helper.dart';
import '../widgets/transaction_widgets.dart';
import '../widgets/cherry_blossom_bg.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';

/// Màn hình Đăng nhập - Phong cách Tết, nền đỏ-cam + hoa đào
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Consumer<AuthViewModel>(
          builder: (context, vm, _) {
            return Stack(
              children: [
                // Nền gradient đỏ-cam + họa tiết hoa đào
                const AuthBackground(),
                SafeArea(
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 56),
                          _buildTitle(),
                          const SizedBox(height: 36),
                          _buildForm(vm),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ── Tiêu đề app (không logo, Playfair Display) ────
  Widget _buildTitle() {
    return Column(
      children: [
        Text(
          AppStrings.appName,
          style: GoogleFonts.playfairDisplay(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          AppStrings.greeting,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: AppColors.textOnGradient,
          ),
        ),
      ],
    );
  }

  // ── Form đăng nhập ───────────────────────────────
  Widget _buildForm(AuthViewModel vm) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.cardShadow,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.login,
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 24),

            // ══ NÚT ĐĂNG NHẬP BẰNG GOOGLE ══
            _buildGoogleSignInButton(vm),
            const SizedBox(height: 20),

            // Đường kẻ "hoặc"
            _buildDividerWithText('hoặc đăng nhập bằng email'),
            const SizedBox(height: 20),

            // Email
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email_outlined),
                hintText: 'example@gmail.com',
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return AppStrings.fieldRequired;
                }
                if (!RegExp(
                  r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                ).hasMatch(v.trim())) {
                  return 'Email không hợp lệ';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Password
            TextFormField(
              controller: _passwordCtrl,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                labelText: AppStrings.password,
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? AppStrings.fieldRequired
                  : null,
            ),

            // Quên mật khẩu
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ForgotPasswordScreen(),
                  ),
                ),
                child: Text(
                  AppStrings.forgotPassword,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Nút đăng nhập - Gradient CTA vàng-cam
            GradientButton(
              label: AppStrings.login,
              icon: Icons.login_rounded,
              isLoading: vm.isLoading,
              onPressed: vm.isLoading ? null : _handleEmailLogin,
            ),
            const SizedBox(height: 20),

            // Đăng ký
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  AppStrings.noAccount,
                  style: GoogleFonts.poppins(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    vm.clearError();
                    vm.clearSuccess();
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RegisterScreen()),
                    );
                  },
                  child: Text(
                    AppStrings.registerNow,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── Nút Google Sign-In ───────────────────────────
  Widget _buildGoogleSignInButton(AuthViewModel vm) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: vm.isLoading ? null : _handleGoogleSignIn,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: Colors.white,
        ),
        icon: Image.network(
          'https://developers.google.com/identity/images/g-logo.png',
          height: 24,
          width: 24,
          errorBuilder: (context, error, stackTrace) =>
              const Icon(Icons.g_mobiledata, size: 28, color: Colors.red),
        ),
        label: Text(
          'Đăng nhập bằng Google',
          style: GoogleFonts.poppins(
            color: AppColors.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // ── Đường kẻ "hoặc" ─────────────────────────────
  Widget _buildDividerWithText(String text) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.border)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            text,
            style: GoogleFonts.poppins(color: AppColors.textHint, fontSize: 12),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.border)),
      ],
    );
  }

  void _handleEmailLogin() async {
    if (!_formKey.currentState!.validate()) return;
    final success = await context.read<AuthViewModel>().signInWithEmail(
      _emailCtrl.text,
      _passwordCtrl.text,
    );

    if (!mounted) return;
    final vm = context.read<AuthViewModel>();
    if (success) {
      ToastHelper.showSuccess(
        context,
        vm.successMessage ?? 'Đăng nhập thành công',
      );
    } else if (vm.errorMessage != null) {
      ToastHelper.showError(context, vm.errorMessage!);
    }
  }

  void _handleGoogleSignIn() async {
    final success = await context.read<AuthViewModel>().signInWithGoogle();

    if (!mounted) return;
    final vm = context.read<AuthViewModel>();
    if (success) {
      ToastHelper.showSuccess(context, 'Đăng nhập Google thành công');
    } else if (vm.errorMessage != null) {
      ToastHelper.showError(context, vm.errorMessage!);
    }
  }
}
