import '../../../../core/json_parser.dart';

/// Satu record `GET /setting`.
///
/// Field `tri_semester`, `dprint`, `pmb_thn_akademik`, dan `*_nilai_baru`
/// sengaja diabaikan. Tanggal yang tidak valid (`0000-00-00`, kosong, null)
/// disimpan sebagai `null`, bukan `DateTime` palsu.
class AcademicSetting {
  const AcademicSetting({
    required this.id,
    required this.sebelumMk,
    required this.setelahMk,
    required this.akhirAbsen,
    required this.waktuSks,
    required this.statusRaw,
    required this.thnAkademik,
    required this.semester,
    required this.tanggalMulaiEfektif,
    required this.tanggalAkhirEfektif,
    required this.tanggalTutupDaftar,
  });

  factory AcademicSetting.fromJson(Map<String, dynamic> json) {
    return AcademicSetting(
      id: ApiJson.integer(json['id']),
      sebelumMk: ApiJson.integer(json['sebelum_mk']),
      setelahMk: ApiJson.integer(json['setelah_mk']),
      akhirAbsen: ApiJson.integer(json['akhir_absen']),
      waktuSks: ApiJson.integer(json['waktu_sks']),
      statusRaw: ApiJson.text(json['status']),
      thnAkademik: ApiJson.text(json['thn_akademik']),
      semester: ApiJson.text(json['semester']),
      tanggalMulaiEfektif: _dateText(json['tanggal_mulai_efektif']),
      tanggalAkhirEfektif: _dateText(json['tanggal_akhir_efektif']),
      tanggalTutupDaftar: _dateText(json['tanggal_tutup_daftar']),
    );
  }

  static String? _dateText(Object? value) {
    final raw = ApiJson.text(value);
    if (raw.isEmpty || raw == '0000-00-00') return null;
    return DateTime.tryParse(raw.replaceFirst(' ', 'T')) == null ? null : raw;
  }

  final int id;
  final int sebelumMk;
  final int setelahMk;
  final int akhirAbsen;
  final int waktuSks;
  final String statusRaw;
  final String thnAkademik;
  final String semester;
  final String? tanggalMulaiEfektif;
  final String? tanggalAkhirEfektif;
  final String? tanggalTutupDaftar;

  /// TODO: arti `status == "1"` belum dikonfirmasi backend; saat ini dipakai
  /// sebagai penanda record aktif sesuai kontrak sementara.
  bool get isActive => statusRaw == '1';
}
