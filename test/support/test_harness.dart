import 'package:bas/app/app_theme.dart';
import 'package:bas/data/demo_repository.dart';
import 'package:bas/features/attendance/data/models/kehadiran_model.dart';
import 'package:bas/features/attendance/data/repositories/kehadiran_repository.dart';
import 'package:bas/features/certificate/data/models/sertifikat_model.dart';
import 'package:bas/features/certificate/data/repositories/sertifikat_repository.dart';
import 'package:bas/features/finance/data/models/finance_model.dart';
import 'package:bas/features/finance/data/repositories/finance_repository.dart';
import 'package:bas/features/guidance/data/models/bimbingan_model.dart';
import 'package:bas/features/guidance/data/repositories/bimbingan_repository.dart';
import 'package:bas/features/information/data/models/informasi_model.dart';
import 'package:bas/features/information/data/repositories/informasi_repository.dart';
import 'package:bas/features/mahasiswa/data/models/mahasiswa_model.dart';
import 'package:bas/features/mahasiswa/data/repositories/mahasiswa_repository.dart';
import 'package:bas/features/news/data/models/berita_model.dart';
import 'package:bas/features/news/data/repositories/berita_repository.dart';
import 'package:bas/features/krs/data/models/krs_model.dart';
import 'package:bas/features/krs/data/models/matkul_paket_model.dart';
import 'package:bas/features/krs/data/repositories/krs_repository.dart';
import 'package:bas/features/krs/data/repositories/matkul_paket_repository.dart';
import 'package:bas/features/setting/data/models/setting_model.dart';
import 'package:bas/features/setting/data/repositories/setting_repository.dart';
import 'package:bas/state/app_controller.dart';
import 'package:bas/state/app_session.dart';
import 'package:bas/state/session_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Konstanta kredensial demo yang dipakai seluruh pengujian.
///
/// NPM harus >= 5 digit angka dan password >= 4 karakter.
const String demoNpm = '12523030';
const String demoPassword = 'demo1234';

/// Alias untuk kompatibilitas test lama yang masih memakai demoUsername.
const String demoUsername = demoNpm;

/// Repository mahasiswa palsu - tidak pernah menyentuh jaringan.
class FakeMahasiswaRepository implements MahasiswaRepository {
  FakeMahasiswaRepository({this.records = const <Mahasiswa>[]});

  final List<Mahasiswa> records;

  @override
  Future<List<Mahasiswa>> fetchByNpm(String npm) async {
    final trimmed = npm.trim();
    return records
        .where((mahasiswa) => mahasiswa.npm.trim() == trimmed)
        .toList(growable: false);
  }
}

/// Profil default yang dipakai test.
const Mahasiswa demoMahasiswa = Mahasiswa(
  npm: demoNpm,
  nama: 'Siti Aminah',
  tempatLahir: 'Bandung',
  tglLahir: '2004-01-01',
  agama: 'Islam',
  kelamin: 'P',
  alamat: 'Jl. Contoh No. 1',
  handphone: '081234567890',
  email: 'siti.aminah@example.com',
  kdProgstudi: 'TRM',
  kdJenjang: 'D4',
  kdKelas: 'A',
  tahunMasuk: '2023/2024',
  foto: 'aa_sof.png',
  status: '1',
);

/// Repository demo tanpa penundaan (cepat dan stabil untuk pengujian).
DemoRepository fastRepository({bool simulateFailure = false}) =>
    DemoRepository(latency: Duration.zero, simulateFailure: simulateFailure);

/// Penyimpanan sesi di memori untuk pengujian tanpa plugin Flutter.
class FakeSessionStorage implements SessionStorage {
  AppSession? _session;

  @override
  Future<AppSession?> read() async => _session;

  @override
  Future<void> write(AppSession session) async => _session = session;

  @override
  Future<void> clear() async => _session = null;
}

/// Membuat [AppController] baru dengan data mahasiswa palsu.
///
/// [withDemoUser] tidak lagi relevan (tidak ada randomuser.me),
/// parameter dipertahankan untuk kompatibilitas test lama.
Future<AppController> createController({
  bool withDemoUser = true,
  FinanceRepository? financeRepository,
  AcademicSettingRepository? settingRepository,
  SessionStorage? sessionStorage,
  DateTime Function()? clock,
  bool startPeriodTimer = false,
}) async {
  return AppController(
    mahasiswaRepository: FakeMahasiswaRepository(
      records: const <Mahasiswa>[demoMahasiswa],
    ),
    financeRepository: financeRepository,
    settingRepository: settingRepository,
    sessionStorage: sessionStorage ?? FakeSessionStorage(),
    clock: clock,
    startPeriodTimer: startPeriodTimer,
  );
}

/// Membuat controller yang sudah memiliki sesi (sudah "login").
Future<AppController> createLoggedInController() async {
  final controller = await createController();
  await controller.login(demoNpm, demoPassword);
  return controller;
}

/// Membungkus widget dengan tema aplikasi.
Widget wrapWithTheme(Widget child) {
  return MaterialApp(theme: AppTheme.build(), home: child);
}

/// Menonaktifkan pengambilan font saat runtime agar pengujian tidak
/// melakukan permintaan jaringan.
void disableRuntimeFontFetching() {
  GoogleFonts.config.allowRuntimeFetching = false;
}

class FakeKehadiranRepository implements KehadiranRepository {
  FakeKehadiranRepository({this.records = const <Kehadiran>[]});

  final List<Kehadiran> records;
  final List<KehadiranRequest> created = <KehadiranRequest>[];

  @override
  Future<List<Kehadiran>> fetchByNpm(String npm) async =>
      records.where((item) => item.userid == npm.trim()).toList();

  @override
  Future<Kehadiran> create(KehadiranRequest request) async {
    created.add(request);
    return Kehadiran.fromJson(<String, dynamic>{
      'id': created.length + 1,
      ...request.toJson(),
    });
  }
}

class FakeSertifikatRepository implements SertifikatRepository {
  FakeSertifikatRepository({this.records = const <Sertifikat>[]});

  final List<Sertifikat> records;
  final List<SertifikatRequest> created = <SertifikatRequest>[];

  @override
  Future<List<Sertifikat>> fetchByNpm(String npm) async =>
      records.where((item) => item.npm == npm.trim()).toList();

  @override
  Future<Sertifikat> create(SertifikatRequest request) async {
    created.add(request);
    return Sertifikat.fromJson(<String, dynamic>{
      'id_sertifikat': created.length + 1,
      ...request.toJson(),
    });
  }
}

class FakeBimbinganRepository implements BimbinganRepository {
  FakeBimbinganRepository({this.records = const <Bimbingan>[]});

  final List<Bimbingan> records;

  @override
  Future<List<Bimbingan>> fetchByNpm(String npm) async =>
      records.where((item) => item.npm == npm.trim()).toList();
}

class FakeFinanceRepository implements FinanceRepository {
  FakeFinanceRepository({
    this.records = const <FinancePayment>[],
    this.krsAccess,
  });

  final List<FinancePayment> records;
  final KrsAccess? krsAccess;

  @override
  Future<List<FinancePayment>> fetchByNpm(String npm) async =>
      records.where((item) => item.npm == npm.trim()).toList();

  @override
  Future<KrsAccess> checkKrsAccess(String npm) async =>
      krsAccess ?? KrsAccess.unverifiable(KrsAccess.missingFieldMessage);
}

class FakeAcademicSettingRepository implements AcademicSettingRepository {
  FakeAcademicSettingRepository({this.setting});

  final AcademicSetting? setting;

  @override
  Future<AcademicSetting?> fetchActive() async => setting;
}

class FakeBeritaRepository implements BeritaRepository {
  FakeBeritaRepository({this.records = const <Berita>[]});

  final List<Berita> records;

  @override
  Future<List<Berita>> fetchAll() async => records;
}

class FakeInformasiRepository implements InformasiRepository {
  FakeInformasiRepository({this.records = const <Informasi>[]});

  final List<Informasi> records;

  @override
  Future<List<Informasi>> fetchAll() async => records;

  @override
  Future<List<Informasi>> fetchFromSofi() async => records
      .where(
        (item) =>
            item.informasiDari.trim() == InformasiRepository.sofiSourceName,
      )
      .toList(growable: false);
}

class FakeKrsRepository implements KrsRepository {
  FakeKrsRepository({this.records = const <KrsItem>[]});

  final List<KrsItem> records;

  @override
  Future<List<KrsItem>> fetchByNpm(String npm) async =>
      records.where((item) => item.npm == npm.trim()).toList(growable: false);
}

class FakeMatkulPaketRepository implements MatkulPaketRepository {
  FakeMatkulPaketRepository({
    this.records = const <MatkulPaketItem>[],
    this.failCodes = const <String>{},
  });

  final List<MatkulPaketItem> records;
  final Set<String> failCodes;
  final List<String> submittedPayloads = <String>[];

  @override
  Future<List<MatkulPaketItem>> fetchByNpm(String npm) async =>
      records.where((item) => item.npm == npm.trim()).toList(growable: false);

  @override
  Future<KrsSubmitResult> submit(
    List<MatkulPaketItem> items,
    String npm,
  ) async {
    final successfulKeys = <String>[];
    final failed = <String>[];

    for (final item in items) {
      submittedPayloads.add(item.toKontrakPayload(npm).toString());
      if (failCodes.contains(item.kdMatkul)) {
        failed.add('${item.kdMatkul}: server menolak permintaan');
      } else {
        successfulKeys.add(item.key);
      }
    }

    return KrsSubmitResult(
      successCount: successfulKeys.length,
      successfulKeys: successfulKeys,
      failed: failed,
    );
  }
}
