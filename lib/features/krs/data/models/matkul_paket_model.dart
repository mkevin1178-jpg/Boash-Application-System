import '../../../../core/json_parser.dart';

/// Satu paket mata kuliah dari endpoint `/matkul_paket`.
///
/// Field `id` bisa int/string, `tahun` dan `tri_semester` diabaikan.
/// Payload pengajuan selalu memakai `group_id_nonreg: 0` dan `status: 0`
/// karena keduanya bukan hasil pilihan pengguna.
class MatkulPaketItem {
  const MatkulPaketItem({
    required this.id,
    required this.npm,
    required this.kdMatkul,
    required this.kdKelas,
    required this.thnAkademik,
    required this.semester,
    required this.thnAkademikNow,
    required this.semesterNow,
    required this.groupIdNonreg,
    required this.statusRaw,
  });

  factory MatkulPaketItem.fromJson(Map<String, dynamic> json) {
    return MatkulPaketItem(
      id: ApiJson.integer(json['id']),
      npm: ApiJson.text(json['npm']),
      kdMatkul: ApiJson.text(json['kd_matkul']),
      kdKelas: ApiJson.text(json['kd_kelas']),
      thnAkademik: ApiJson.text(json['thn_akademik']),
      semester: ApiJson.integer(json['semester']),
      thnAkademikNow: ApiJson.text(json['thn_akademik_now']),
      semesterNow: ApiJson.text(json['semester_now']),
      groupIdNonreg: ApiJson.integer(json['group_id_nonreg']),
      statusRaw: ApiJson.integer(json['status']),
    );
  }

  final int id;
  final String npm;
  final String kdMatkul;
  final String kdKelas;
  final String thnAkademik;
  final int semester;
  final String thnAkademikNow;
  final String semesterNow;
  final int groupIdNonreg;
  final int statusRaw;

  /// Kunci unik paket, sama dengan kunci dedupe KRS.
  String get key => '$kdMatkul#$thnAkademik#$semester';

  /// Bentuk final yang dikirim ke `POST /kontrak_mk`.
  Map<String, dynamic> toKontrakPayload(String npm) => <String, dynamic>{
    'npm': npm.trim(),
    'kd_matkul': kdMatkul,
    'kd_kelas': kdKelas,
    'thn_akademik': thnAkademik,
    'semester': semester,
    'thn_akademik_now': thnAkademikNow,
    'semester_now': semesterNow,
    'group_id_nonreg': 0,
    'status': 0,
  };
}
