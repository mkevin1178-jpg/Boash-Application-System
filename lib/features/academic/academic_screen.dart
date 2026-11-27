import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/load_state.dart';
import '../../data/demo_repository.dart';
import '../../features/finance/data/repositories/finance_repository.dart';
import '../../state/app_controller.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/academic_period_banner.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/contact_admin_dialog.dart';
import '../../widgets/demo_note.dart';
import '../../widgets/menu_icon_tile.dart';
import '../../widgets/page_header.dart';
import 'assignments_screen.dart';
import 'attendance_screen.dart';
import '../attendance/presentation/kehadiran_screen.dart';
import '../certificate/presentation/sertifikat_screen.dart';
import '../finance/presentation/finance_screen.dart';
import '../guidance/presentation/bimbingan_screen.dart';
import '../information/presentation/informasi_screen.dart';
import '../nilai/presentation/nilai_list_screen.dart';
import 'dhs_screen.dart';
import 'krs_screen.dart';
import 'ktm_screen.dart';
import 'materials_screen.dart';
import 'qr_scanner_screen.dart';

/// Halaman Akademik — satu pintu ke Materi, Tugas, Nilai, Presensi, KTM,
/// KRS, dan DHS.
class AcademicScreen extends StatefulWidget {
  const AcademicScreen({
    super.key,
    required this.controller,
    required this.repository,
  });

  final AppController controller;
  final DemoRepository repository;

  @override
  State<AcademicScreen> createState() => _AcademicScreenState();
}

class _AcademicScreenState extends State<AcademicScreen> {
  @override
  void initState() {
    super.initState();
    // Status KRS disiapkan sekali di sini dan dipakai bareng layar KRS.
    widget.controller.loadKrsAccess();
  }

  /// Mengambil hasil cache; bila masih berjalan, tunggu hingga selesai.
  Future<KrsAccess?> _cachedKrsAccess() async {
    final state = widget.controller.krsAccessState;
    if (state is LoadSuccess<KrsAccess>) return state.data;
    if (state is LoadIdle<KrsAccess>) {
      return widget.controller.loadKrsAccess();
    }

    final completer = Completer<KrsAccess?>();
    void listener() {
      final current = widget.controller.krsAccessState;
      if (current is LoadSuccess<KrsAccess> && !completer.isCompleted) {
        completer.complete(current.data);
      }
      if (current is LoadIdle<KrsAccess> && !completer.isCompleted) {
        completer.complete(null);
      }
    }

    widget.controller.addListener(listener);
    try {
      return await completer.future;
    } finally {
      widget.controller.removeListener(listener);
    }
  }

  Future<void> _refreshPeriod() =>
      widget.controller.loadAcademicPeriod(force: true);

  Future<void> _open(Widget screen) {
    return Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  Future<void> _openKrs() async {
    final npm = widget.controller.session?.npm.trim();
    if (npm == null || npm.isEmpty) {
      showAppSnackBar(
        context,
        'Sesi mahasiswa tidak ditemukan. Silakan masuk kembali.',
        variant: AppSnackBarVariant.error,
      );
      return;
    }

    final access = await _cachedKrsAccess();
    if (!mounted) return;

    if (access == null) {
      showAppSnackBar(
        context,
        'Pemeriksaan izin KRS masih berlangsung. Coba lagi sebentar.',
      );
      return;
    }

    if (!access.canInputKrs) {
      await showContactAdminDialog(context, detail: access.message);
      return;
    }

    await _open(KrsScreen(controller: widget.controller));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _refreshPeriod,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: AppSpacing.pageBottom),
            children: [
              const PageHeader(
                title: 'Akademik',
                subtitle: 'Materi, tugas, nilai, presensi, KTM, KRS, dan DHS',
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageH,
                  0,
                  AppSpacing.pageH,
                  AppSpacing.md,
                ),
                child: AcademicPeriodBanner(
                  controller: widget.controller.periodController,
                  onRefresh: _refreshPeriod,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageH,
                  AppSpacing.xl,
                  AppSpacing.pageH,
                  AppSpacing.md,
                ),
                child: GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: AppSpacing.lg,
                  crossAxisSpacing: AppSpacing.sm,
                  childAspectRatio: 0.85,
                  children: [
                    MenuIconTile(
                      icon: Icons.menu_book_outlined,
                      label: 'Materi',
                      onTap: () => _open(
                        MaterialsScreen(
                          controller: widget.controller,
                          repository: widget.repository,
                        ),
                      ),
                    ),
                    MenuIconTile(
                      icon: Icons.assignment_outlined,
                      label: 'Tugas',
                      onTap: () => _open(
                        AssignmentsScreen(
                          controller: widget.controller,
                          repository: widget.repository,
                        ),
                      ),
                    ),
                    MenuIconTile(
                      icon: Icons.bar_chart_outlined,
                      label: 'Nilai',
                      onTap: () => _open(
                        NilaiListScreen(
                          npm: widget.controller.session?.npm ?? '',
                        ),
                      ),
                    ),
                    MenuIconTile(
                      icon: Icons.fact_check_outlined,
                      label: 'Presensi',
                      onTap: () => _open(
                        AttendanceScreen(
                          controller: widget.controller,
                          repository: widget.repository,
                        ),
                      ),
                    ),
                    MenuIconTile(
                      icon: Icons.badge_outlined,
                      label: 'KTM',
                      onTap: () =>
                          _open(KtmScreen(controller: widget.controller)),
                    ),
                    ListenableBuilder(
                      listenable: widget.controller,
                      builder: (context, _) {
                        final state = widget.controller.krsAccessState;
                        final showBadge =
                            state is LoadSuccess<KrsAccess> &&
                            !state.data.canInputKrs;
                        return MenuIconTile(
                          icon: Icons.edit_note_outlined,
                          label: 'KRS',
                          onTap: _openKrs,
                          showBadge: showBadge,
                        );
                      },
                    ),
                    MenuIconTile(
                      icon: Icons.receipt_long_outlined,
                      label: 'DHS',
                      onTap: () =>
                          _open(DhsScreen(controller: widget.controller)),
                    ),
                    MenuIconTile(
                      icon: Icons.qr_code_scanner,
                      label: 'Scan QR',
                      onTap: () => _open(
                        QrScannerScreen(
                          controller: widget.controller,
                          repository: widget.repository,
                        ),
                      ),
                    ),
                    MenuIconTile(
                      icon: Icons.fact_check,
                      label: 'Kehadiran API',
                      onTap: () => _open(
                        KehadiranScreen(
                          npm: widget.controller.session?.npm ?? '',
                        ),
                      ),
                    ),
                    MenuIconTile(
                      icon: Icons.workspace_premium_outlined,
                      label: 'Sertifikat',
                      onTap: () => _open(
                        SertifikatScreen(
                          npm: widget.controller.session?.npm ?? '',
                        ),
                      ),
                    ),
                    MenuIconTile(
                      icon: Icons.menu_book_outlined,
                      label: 'Bimbingan',
                      onTap: () => _open(
                        BimbinganScreen(
                          npm: widget.controller.session?.npm ?? '',
                        ),
                      ),
                    ),
                    MenuIconTile(
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'Finance',
                      onTap: () => _open(
                        FinanceScreen(
                          npm: widget.controller.session?.npm ?? '',
                        ),
                      ),
                    ),
                    MenuIconTile(
                      icon: Icons.info_outline,
                      label: 'Informasi',
                      onTap: () => _open(const InformasiScreen()),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageH,
                  0,
                  AppSpacing.pageH,
                  AppSpacing.md,
                ),
                child: Row(
                  children: const [
                    Text(
                      'Mata kuliah semester berjalan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(width: AppSpacing.sm),
                    DemoNote(text: 'Data simulasi', compact: true),
                  ],
                ),
              ),
              ..._courseCards(context),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _courseCards(BuildContext context) {
    const courses = [
      ('MK-01', 'Pemrograman Mobile', 'Dr. Rina Kusuma', 3),
      ('MK-02', 'Basis Data', 'Bagus Santoso', 3),
      ('MK-03', 'Jaringan Komputer', 'Siti Aminah', 3),
      ('MK-04', 'Pemrograman Web', 'Andi Pratama', 3),
      ('MK-05', 'Multimedia', 'Dewi Lestari', 3),
      ('MK-06', 'Statistika', 'Fajar Nugroho', 2),
      ('MK-07', 'Kecerdasan Buatan', 'Nadia Puspita', 3),
      ('MK-08', 'Keamanan Siber', 'Yoga Saputra', 3),
    ];

    return [
      for (final course in courses)
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageH,
            0,
            AppSpacing.pageH,
            AppSpacing.md,
          ),
          child: AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            onTap: () => _open(
              MaterialsScreen(
                controller: widget.controller,
                repository: widget.repository,
                courseCode: course.$1,
                courseName: course.$2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: AppColors.iconBg,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      course.$1,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.iconNavy,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        course.$2,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${course.$3} - ${course.$4} SKS',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
        ),
    ];
  }
}
