import 'package:flutter/material.dart';

/// Tất cả màu sắc của app Lì Xì Tracker
/// Màu chủ đề lấy từ Stitch: đỏ #f20d0d, nền trắng, style Tết
class AppColors {
  AppColors._(); // Không cho khởi tạo

  // ── Màu chủ đề chính ──────────────────────────────
  static const Color primary = Color(0xFFE53935);       // Đỏ chính
  static const Color primaryDark = Color(0xFFB71C1C);   // Đỏ đậm
  static const Color primaryLight = Color(0xFFFFCDD2);  // Đỏ nhạt

  // ── Màu vàng / highlight ─────────────────────────
  static const Color gold = Color(0xFFFFB300);          // Vàng Tết
  static const Color goldLight = Color(0xFFFFF8E1);     // Vàng rất nhạt

  // ── Màu giao dịch ───────────────────────────────
  static const Color income = Color(0xFF43A047);        // Xanh - nhận
  static const Color expense = Color(0xFFE53935);       // Đỏ - cho
  static const Color incomeLight = Color(0xFFE8F5E9);   // Xanh nhạt
  static const Color expenseLight = Color(0xFFFFEBEE);  // Đỏ nhạt

  // ── Nền & bề mặt ────────────────────────────────
  static const Color background = Color(0xFFFFFFFF);    // Nền trắng tinh
  static const Color surface = Color(0xFFFFFFFF);       // Thẻ trắng
  static const Color surfaceVariant = Color(0xFFF5F5F5);

  // ── Đường kẻ ────────────────────────────────────
  static const Color divider = Color(0xFFEEEEEE);
  static const Color border = Color(0xFFE0E0E0);

  // ── Chữ ─────────────────────────────────────────
  static const Color textPrimary = Color(0xFF1C1C1E);
  static const Color textSecondary = Color(0xFF6D6D72);
  static const Color textHint = Color(0xFFAEAEB2);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // ── Thanh điều hướng ────────────────────────────
  static const Color navActive = Color(0xFFE53935);
  static const Color navInactive = Color(0xFFAEAEB2);
}
