import 'dart:math';
import 'package:flutter/material.dart';

/// CustomPainter vẽ họa tiết hoa đào nhỏ mờ làm texture nền
/// Dùng cho các màn hình auth (login, register, forgot password)
class CherryBlossomPainter extends CustomPainter {
  final double opacity;

  CherryBlossomPainter({this.opacity = 0.1});

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(42); // Seed cố định để pattern không thay đổi
    final paint = Paint()..style = PaintingStyle.fill;

    // Vẽ ~30 hoa đào rải đều
    for (int i = 0; i < 30; i++) {
      final cx = random.nextDouble() * size.width;
      final cy = random.nextDouble() * size.height;
      final flowerSize = 8.0 + random.nextDouble() * 18; // 8-26px
      final flowerOpacity = opacity * (0.5 + random.nextDouble() * 0.5);

      paint.color = Colors.white.withValues(alpha: flowerOpacity);

      _drawCherryBlossom(canvas, Offset(cx, cy), flowerSize, paint, random);
    }

    // Thêm vài cánh hoa rơi rải rác
    for (int i = 0; i < 15; i++) {
      final cx = random.nextDouble() * size.width;
      final cy = random.nextDouble() * size.height;
      final petalSize = 4.0 + random.nextDouble() * 8;
      final petalOpacity = opacity * (0.3 + random.nextDouble() * 0.4);

      paint.color = Colors.white.withValues(alpha: petalOpacity);

      _drawPetal(
        canvas,
        Offset(cx, cy),
        petalSize,
        random.nextDouble() * 2 * pi,
        paint,
      );
    }
  }

  /// Vẽ một bông hoa đào 5 cánh
  void _drawCherryBlossom(
    Canvas canvas,
    Offset center,
    double size,
    Paint paint,
    Random random,
  ) {
    final petalCount = 5;
    final angle = random.nextDouble() * 2 * pi; // Xoay ngẫu nhiên

    for (int i = 0; i < petalCount; i++) {
      final petalAngle = angle + (2 * pi / petalCount) * i;
      final petalCenter = Offset(
        center.dx + cos(petalAngle) * size * 0.35,
        center.dy + sin(petalAngle) * size * 0.35,
      );

      // Mỗi cánh hoa là hình ellipse
      canvas.save();
      canvas.translate(petalCenter.dx, petalCenter.dy);
      canvas.rotate(petalAngle);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: size * 0.45,
          height: size * 0.28,
        ),
        paint,
      );
      canvas.restore();
    }

    // Nhụy hoa (chấm tròn nhỏ ở giữa)
    final centerPaint = Paint()
      ..color = Colors.white.withValues(alpha: paint.color.a * 0.6)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, size * 0.08, centerPaint);
  }

  /// Vẽ một cánh hoa đơn lẻ (rời rạc, như cánh hoa rơi)
  void _drawPetal(
    Canvas canvas,
    Offset center,
    double size,
    double angle,
    Paint paint,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: size, height: size * 0.55),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Widget bọc nền gradient + họa tiết hoa đào cho auth screens
class AuthBackground extends StatelessWidget {
  const AuthBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Gradient nền đỏ-cam Tết
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-0.5, -1.0),
              end: Alignment(0.5, 1.0),
              stops: [0.0, 0.4, 1.0],
              colors: [Color(0xFF8B0000), Color(0xFFC41E3A), Color(0xFFFF6B00)],
            ),
          ),
        ),
        // Họa tiết hoa đào mờ
        Positioned.fill(
          child: CustomPaint(painter: CherryBlossomPainter(opacity: 0.1)),
        ),
      ],
    );
  }
}
