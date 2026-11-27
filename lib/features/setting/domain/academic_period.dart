import '../data/models/setting_model.dart';

/// Zona waktu yang dipakai untuk menghitung "hari ini" periode akademik.
const Duration jakartaOffset = Duration(hours: 7);

/// Periode akademik turunan dari record `/setting` aktif.
///
/// Semua perbandingan waktu dilakukan sebagai instan UTC yang sudah
/// disesuaikan dengan UTC+7, jadi jam perangkat tidak menggeser batas hari.
class AcademicPeriod {
  const AcademicPeriod({
    required this.thnAkademik,
    required this.semester,
    required this.mulai,
    required this.akhir,
    required this.tutupDaftar,
    required this.isActive,
  });

  factory AcademicPeriod.fromSetting(
    AcademicSetting setting, {
    DateTime Function()? clock,
  }) {
    return AcademicPeriod(
      thnAkademik: setting.thnAkademik,
      semester: setting.semester,
      mulai: _boundary(setting.tanggalMulaiEfektif, endOfDay: false),
      akhir: _boundary(setting.tanggalAkhirEfektif, endOfDay: true),
      tutupDaftar: _boundary(setting.tanggalTutupDaftar, endOfDay: true),
      isActive: setting.isActive,
    );
  }

  final String thnAkademik;
  final String semester;
  final DateTime? mulai;
  final DateTime? akhir;
  final DateTime? tutupDaftar;
  final bool isActive;

  /// Label pendek, misalnya `Genap 2024/2025`.
  String get label {
    final name = semester.isEmpty
        ? '-'
        : semester[0].toUpperCase() + semester.substring(1);
    return thnAkademik.isEmpty ? name : '$name $thnAkademik';
  }

  /// `true` bila record aktif dan sekarang berada di dalam rentang berlaku.
  bool isRunning(DateTime now) {
    if (!isActive || mulai == null || akhir == null) return false;
    final current = _jakartaInstant(now);
    return !current.isBefore(mulai!) && !current.isAfter(akhir!);
  }

  /// Pendaftaran dibuka selama periode berjalan dan belum melewati tanggal
  /// tutup. Tanggal tutup yang tidak diset berarti tidak membatasi.
  bool isRegistrationOpen(DateTime now) {
    if (!isRunning(now)) return false;
    if (tutupDaftar == null) return true;
    return !_jakartaInstant(now).isAfter(tutupDaftar!);
  }

  /// Mencocokkan tahun akademik dan semester dari record kontrak/paket.
  ///
  /// Digunakan oleh layar KRS, form pengajuan, dan daftar matkul berjalan.
  /// Kode `1..4` pada field `semester` dipetakan ke ganjil/genap karena data
  /// nyata memakai `semester: "4"` bersama `semester_now: "genap"`.
  bool matchesTerm(
    String thnAkademik, {
    String? semester,
    String? semesterNow,
  }) {
    if (thnAkademik.trim() != this.thnAkademik.trim()) return false;
    final expected = normalizeSemester(this.semester);
    if (expected.isEmpty) return false;
    final candidates = <String>[
      if (semesterNow != null) normalizeSemester(semesterNow),
      if (semester != null) normalizeSemester(semester),
    ];
    return candidates.any((value) => value.isNotEmpty && value == expected);
  }

  static String normalizeSemester(Object? value) {
    final text = value.toString().trim().toLowerCase();
    return switch (text) {
      '1' || '3' => 'ganjil',
      '2' || '4' => 'genap',
      _ => text,
    };
  }

  /// Mengubah `yyyy-MM-dd` menjadi batas hari Asia/Jakarta dalam instan UTC.
  static DateTime? _boundary(Object? value, {required bool endOfDay}) {
    final raw = value?.toString().trim() ?? '';
    if (raw.isEmpty) return null;
    final parsed = DateTime.tryParse(raw.replaceFirst(' ', 'T'));
    if (parsed == null) return null;
    return DateTime.utc(
      parsed.year,
      parsed.month,
      parsed.day,
      endOfDay ? 23 : 0,
      endOfDay ? 59 : 0,
      endOfDay ? 59 : 0,
    ).subtract(jakartaOffset);
  }

  /// Menyamakan instan [value] dengan jam dinding Asia/Jakarta.
  static DateTime _jakartaInstant(DateTime value) {
    final wall = value.toUtc().add(jakartaOffset);
    return DateTime.utc(
      wall.year,
      wall.month,
      wall.day,
      wall.hour,
      wall.minute,
      wall.second,
      wall.millisecond,
      wall.microsecond,
    ).subtract(jakartaOffset);
  }
}
