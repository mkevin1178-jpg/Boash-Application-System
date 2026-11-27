import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Dialog bersama untuk akses KRS yang belum tersedia.
///
/// Gaya mengikuti dialog konfirmasi logout: `AlertDialog` dengan tombol
/// `TextButton` "OK". [detail] ditampilkan kecil di bawah pesan utama.
Future<void> showContactAdminDialog(BuildContext context, {String? detail}) {
  return showDialog<void>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Akses KRS belum tersedia'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Hubungi administrasi kampus.'),
            if (detail != null && detail.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                detail,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      );
    },
  );
}
