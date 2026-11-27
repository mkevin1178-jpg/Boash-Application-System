import 'package:flutter/material.dart';

import '../core/load_state.dart';
import '../features/setting/domain/academic_period.dart';
import '../features/setting/presentation/academic_period_controller.dart';
import '../theme/app_spacing.dart';
import 'status_badge.dart';

/// Banner ringkas yang menjelaskan status periode akademik dari `/setting`.
class AcademicPeriodBanner extends StatelessWidget {
  const AcademicPeriodBanner({
    super.key,
    required this.controller,
    this.onRefresh,
  });

  final AcademicPeriodController controller;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final state = controller.state;
        final period = controller.period;
        final now = DateTime.now();

        late final StatusBadge badge;
        if (state is LoadIdle || state is LoadLoading) {
          badge = StatusBadge.neutral(
            'Memuat periode akademik...',
            icon: Icons.hourglass_top_outlined,
          );
        } else if (state is LoadError) {
          badge = StatusBadge.danger(
            'Periode tidak dapat dimuat',
            icon: Icons.cloud_off_outlined,
          );
        } else if (period == null) {
          badge = StatusBadge.neutral(
            'Periode akademik belum tersedia dari server',
            icon: Icons.info_outline,
          );
        } else if (period.isRunning(now)) {
          badge = StatusBadge.success(
            'Periode ${period.label} sedang berjalan',
            icon: Icons.check_circle_outline,
          );
        } else {
          final end = period.akhir == null
              ? 'jadwal belum tersedia'
              : 'berakhir ${_shortDate(period.akhir!)}';
          badge = StatusBadge.warning(
            'Periode tidak berjalan ($end)',
            icon: Icons.event_busy_outlined,
          );
        }

        return Row(
          children: [
            Expanded(child: badge),
            if (onRefresh != null) ...[
              const SizedBox(width: AppSpacing.xs),
              IconButton(
                tooltip: 'Muat ulang periode',
                icon: const Icon(Icons.refresh, size: 18),
                onPressed: () => onRefresh!(),
              ),
            ],
          ],
        );
      },
    );
  }

  static String _shortDate(DateTime instant) {
    final local = instant.toUtc().add(jakartaOffset);
    const months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${local.day} ${months[local.month - 1]} ${local.year}';
  }
}
