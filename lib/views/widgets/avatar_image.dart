import 'dart:io';
import 'package:flutter/material.dart';

/// Widget avatar: hỗ trợ URL mạng, đường dẫn file local và fallback logo.
class AvatarImage extends StatelessWidget {
  final String? photoURL;
  final double size;

  const AvatarImage({super.key, this.photoURL, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: SizedBox.square(dimension: size, child: _buildImage()),
    );
  }

  Widget _buildImage() {
    if (photoURL != null && photoURL!.isNotEmpty) {
      if (photoURL!.startsWith('http')) {
        return Image.network(
          photoURL!,
          fit: BoxFit.cover,
          errorBuilder: (_, error, stackTrace) => _fallback(),
        );
      } else {
        return Image.file(
          File(photoURL!),
          fit: BoxFit.cover,
          errorBuilder: (_, error, stackTrace) => _fallback(),
        );
      }
    }
    return _fallback();
  }

  Widget _fallback() =>
      Image.asset('assets/images/logo.png', fit: BoxFit.cover);
}
