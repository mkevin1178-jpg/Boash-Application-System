import 'dart:async';

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_state.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/status_badge.dart';
import '../krs/data/datasources/matkul_paket_remote_ds.dart';
import '../krs/data/repositories/matkul_paket_repository.dart';
import '../krs/presentation/krs_submission_controller.dart';
import '../setting/domain/academic_period.dart';

/// Form pengajuan KRS dari paket mata kuliah aktif.
///
/// Hanya mata kuliah dengan tahun akademik dan `semester_now` sesuai
/// `/setting` yang dapat dipilih. Baris yang sudah ada di kontrak mahasiswa
/// ditampilkan sebagai "Sudah diajukan" dan tidak dapat dipilih ulang.
class KrsSubmissionScreen extends StatefulWidget {
  const KrsSubmissionScreen({
    super.key,
    required this.npm,
    required this.period,
    required this.submittedKeys,
    this.repository,
  });

  final String npm;
  final AcademicPeriod? period;
  final Set<String> submittedKeys;
  final MatkulPaketRepository? repository;

  @override
  State<KrsSubmissionScreen> createState() => _KrsSubmissionScreenState();
}

class _KrsSubmissionScreenState extends State<KrsSubmissionScreen> {
  late final KrsSubmissionController _controller;

  @override
  void initState() {
    super.initState();
    _controller = KrsSubmissionController(
      repository:
          widget.repository ??
          MatkulPaketRepositoryImpl(MatkulPaketRemoteDataSourceImpl()),
      npm: widget.npm,
      period: widget.period,
      submittedKeys: widget.submittedKeys,
    );
    unawaited(_controller.load());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _refresh() => _controller.load(force: true);

  Future<void> _submit() async {
    final result = await _controller.submit();
    if (!mounted || result == null) return;

    if (result.isFullSuccess) {
      showAppSnackBar(
        context,
        result.message,
        variant: AppSnackBarVariant.success,
      );
      Navigator.of(context).pop(true);
      return;
    }
    showAppSnackBar(context, result.message, variant: AppSnackBarVariant.error);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Pengajuan KRS'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          _PeriodInfo(
            period: widget.period,
            registrationOpen: _controller.registrationOpen,
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: _controller,
              builder: (context, _) {
                return switch (_controller.state) {
                  KrsSubmissionLoading() => const LoadingView(
                    message: 'Memuat paket mata kuliah...',
                  ),
                  KrsSubmissionError(:final message) => ErrorState(
                    title: 'Gagal memuat paket mata kuliah',
                    message: message,
                    onRetry: _refresh,
                  ),
                  KrsSubmissionLoaded() => _buildList(),
                };
              },
            ),
          ),
          ListenableBuilder(
            listenable: _controller,
            builder: (context, _) =>
                _SubmitBar(controller: _controller, onSubmit: _submit),
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    final state = _controller.state as KrsSubmissionLoaded;
    if (state.items.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: MediaQuery.sizeOf(context).height * 0.14),
            EmptyState(
              title: 'Belum ada paket mata kuliah',
              message: widget.period == null
                  ? 'Periode akademik belum tersedia.'
                  : 'Belum ada paket mata kuliah untuk periode ini.',
              icon: Icons.inventory_2_outlined,
              actionLabel: 'Coba lagi',
              onAction: _refresh,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageH,
          AppSpacing.sm,
          AppSpacing.pageH,
          AppSpacing.lg,
        ),
        itemCount: state.items.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) {
          final item = state.items[index];
          final enabled =
              !item.alreadySubmitted &&
              _controller.registrationOpen &&
              !_controller.isSubmitting;
          return CheckboxListTile(
            value: state.selected.contains(item.key),
            onChanged: enabled ? (_) => _controller.toggle(item.key) : null,
            activeColor: AppColors.primary,
            title: Text(
              item.nama,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${item.package.kdMatkul} · Kelas '
                '${item.package.kdKelas.isEmpty ? '-' : item.package.kdKelas} · '
                '${item.sksLabel}',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            secondary: item.alreadySubmitted
                ? const StatusBadge.neutral('Sudah diajukan')
                : const StatusBadge.neutral('Tersedia'),
          );
        },
      ),
    );
  }
}

class _PeriodInfo extends StatelessWidget {
  const _PeriodInfo({required this.period, required this.registrationOpen});

  final AcademicPeriod? period;
  final bool registrationOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageH,
        AppSpacing.md,
        AppSpacing.pageH,
        AppSpacing.md,
      ),
      color: AppColors.surface,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Periode pengajuan',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  period?.label ?? 'Belum tersedia',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          if (period == null)
            const StatusBadge.neutral('Belum tersedia')
          else if (registrationOpen)
            const StatusBadge.success('Dibuka')
          else
            const StatusBadge.warning('Ditutup'),
        ],
      ),
    );
  }
}

class _SubmitBar extends StatelessWidget {
  const _SubmitBar({required this.controller, required this.onSubmit});

  final KrsSubmissionController controller;
  final Future<void> Function() onSubmit;

  @override
  Widget build(BuildContext context) {
    final state = controller.state;
    final selectedCount = state is KrsSubmissionLoaded
        ? state.selected.length
        : 0;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageH,
        AppSpacing.md,
        AppSpacing.pageH,
        AppSpacing.pageBottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            controller.period == null
                ? 'Menunggu periode akademik.'
                : !controller.registrationOpen
                ? 'Pendaftaran KRS sudah ditutup.'
                : selectedCount == 0
                ? 'Pilih minimal satu mata kuliah.'
                : '$selectedCount mata kuliah dipilih.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'KIRIM PENGAJUAN',
            icon: Icons.send_outlined,
            isLoading: controller.isSubmitting,
            onPressed: controller.canSubmit ? onSubmit : null,
          ),
        ],
      ),
    );
  }
}
