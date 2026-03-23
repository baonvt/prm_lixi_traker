import 'package:flutter/material.dart';

/// Bảng màu ứng dụng tài chính hiện đại
/// Gradient cam-hồng, glassmorphism, dark nav bar
class AppColors {
  AppColors._();

  // ── Gradient chính (cam đỏ → đỏ hồng → hồng đậm) ──
  static const Color gradientStart = Color(0xFFFF6B35); // Cam đỏ
  static const Color gradientMid = Color(0xFFE8215D); // Đỏ hồng
  static const Color gradientEnd = Color(0xFFC2185B); // Hồng đậm

  // ── Gradient auth/splash (đỏ đậm → đỏ → cam) ───────
  static const Color splashStart = Color(0xFF8B0000); // Đỏ đậm
  static const Color splashMid = Color(0xFFC41E3A); // Đỏ Tết
  static const Color splashEnd = Color(0xFFFF6B00); // Cam

  // ── Accent & CTA (vàng → cam) ───────────────────────
  static const Color accent = Color(0xFFFF6B35); // Cam accent
  static const Color ctaStart = Color(0xFFFFD700); // Vàng gold
  static const Color ctaEnd = Color(0xFFFF8C00); // Cam đậm

  // ── Màu chủ đề chính (tương thích cũ) ──────────────
  static const Color primary = Color(0xFFFF6B35);
  static const Color primaryDark = Color(0xFFC2185B);
  static const Color primaryLight = Color(0xFFFFCDD2);

  // ── Màu giao dịch ──────────────────────────────────
  static const Color income = Color(0xFF2ED573); // Xanh lá - thu nhập
  static const Color expense = Color(0xFFFF4757); // Đỏ - chi tiêu
  static const Color incomeLight = Color(0x1A2ED573); // Xanh nhạt 10%
  static const Color expenseLight = Color(0x1AFF4757); // Đỏ nhạt 10%

  // ── Nền & bề mặt ──────────────────────────────────
  static const Color background = Color(0xFFF8F9FD); // Nền xám rất nhạt
  static const Color surface = Color(0xFFFFFFFF); // Thẻ trắng
  static const Color surfaceVariant = Color(0xFFF5F5F5);
  static const Color cardWhite = Color(0xF2FFFFFF); // Card 95% opacity

  // ── Glassmorphism ──────────────────────────────────
  static const Color glassBg = Color(0x26FFFFFF); // 15% trắng
  static const Color glassBorder = Color(0x33FFFFFF); // 20% trắng

  // ── Đường kẻ ──────────────────────────────────────
  static const Color divider = Color(0xFFEEEEEE);
  static const Color border = Color(0xFFE0E0E0);

  // ── Chữ ──────────────────────────────────────────
  static const Color textPrimary = Color(0xFF1A1A2E); // Gần đen
  static const Color textSecondary = Color(0xFF6D6D72);
  static const Color textHint = Color(0xFFAEAEB2);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnGradient = Color(0xBFFFFFFF); // 75% trắng

  // ── Thanh điều hướng (dark) ────────────────────────
  static const Color navBar = Color(0xFF1A1A2E); // Nền tối
  static const Color navActive = Color(0xFFFF6B35); // Cam active
  static const Color navInactive = Color(0x80FFFFFF); // Trắng 50%

  // ── Vàng / highlight ──────────────────────────────
  static const Color gold = Color(0xFFFFB300);
  static const Color goldLight = Color(0xFFFFF8E1);

  // ── Gradient helpers ──────────────────────────────
  static const LinearGradient mainGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [gradientStart, gradientMid, gradientEnd],
  );

  static const LinearGradient ctaGradient = LinearGradient(
    colors: [ctaStart, ctaEnd],
  );

  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment(-0.5, -1.0), // ~160deg
    end: Alignment(0.5, 1.0),
    stops: [0.0, 0.4, 1.0],
    colors: [splashStart, splashMid, splashEnd],
  );

  static const LinearGradient incomeGradient = LinearGradient(
    colors: [Color(0xFF2ED573), Color(0xFF1B9E4B)],
  );

  static const LinearGradient expenseGradient = LinearGradient(
    colors: [Color(0xFFFF4757), Color(0xFFE8215D)],
  );

  // ── Box shadow helpers ────────────────────────────
  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.15),
      blurRadius: 32,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> get accentGlow => [
    BoxShadow(
      color: accent.withValues(alpha: 0.4),
      blurRadius: 20,
      offset: const Offset(0, 4),
    ),
  ];
}
