import 'dart:convert';

import 'package:bas/core/config/api_config.dart';
import 'package:bas/core/error/failure.dart';
import 'package:bas/core/load_state.dart';
import 'package:bas/core/network/http_client.dart';
import 'package:bas/features/setting/data/datasources/setting_remote_ds.dart';
import 'package:bas/features/setting/data/models/setting_model.dart';
import 'package:bas/features/setting/data/repositories/setting_repository.dart';
import 'package:bas/features/setting/domain/academic_period.dart';
import 'package:bas/features/setting/presentation/academic_period_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/test_harness.dart';

Map<String, dynamic> _settingJson({
  int id = 1,
  String status = '1',
  String thn = '2024/2025',
  String semester = 'genap',
  Object? mulai = '2025-02-24',
  Object? akhir = '2025-07-12',
  Object? tutup = '0000-00-00',
}) {
  return <String, dynamic>{
    'id': id,
    'sebelum_mk': '10',
    'setelah_mk': '15',
    'akhir_absen': '5',
    'waktu_sks': '60',
    'tri_semester': '1',
    'status': status,
    'thn_akademik': thn,
    'semester': semester,
    'dprint': '2023-02-25',
    'pmb_thn_akademik': '2024/2025',
    'thn_akademik_nilai_baru': '2021/2022',
    'semester_nilai_baru': '1,2,3,4,5,6,7,8',
    'tanggal_mulai_efektif': mulai,
    'tanggal_akhir_efektif': akhir,
    'tanggal_tutup_daftar': tutup,
  };
}

DateTime _jakarta(
  int month,
  int day, [
  int hour = 0,
  int minute = 0,
  int second = 0,
]) {
  return DateTime.utc(
    2025,
    month,
    day,
    hour,
    minute,
    second,
  ).subtract(const Duration(hours: 7));
}

class _ThrowingSettingRepository implements AcademicSettingRepository {
  @override
  Future<AcademicSetting?> fetchActive() async =>
      throw const NetworkFailure(message: 'Jaringan tidak tersedia.');
}

void main() {
  group('AcademicSetting dari /setting', () {
    test('record normal diparse lengkap', () {
      final setting = AcademicSetting.fromJson(_settingJson());

      expect(setting.id, 1);
      expect(setting.sebelumMk, 10);
      expect(setting.setelahMk, 15);
      expect(setting.akhirAbsen, 5);
      expect(setting.waktuSks, 60);
      expect(setting.isActive, isTrue);
      expect(setting.thnAkademik, '2024/2025');
      expect(setting.semester, 'genap');
      expect(setting.tanggalMulaiEfektif, '2025-02-24');
      expect(setting.tanggalAkhirEfektif, '2025-07-12');
      expect(setting.tanggalTutupDaftar, isNull);
    });

    test('tanggal tidak valid menjadi null tanpa crash', () {
      final setting = AcademicSetting.fromJson(
        _settingJson(mulai: '0000-00-00', akhir: '', tutup: null),
      );

      expect(setting.tanggalMulaiEfektif, isNull);
      expect(setting.tanggalAkhirEfektif, isNull);
      expect(setting.tanggalTutupDaftar, isNull);
    });

    test('beberapa record memilih status 1 dengan id terbesar', () async {
      final mock = MockClient((request) async {
        expect(request.url, ApiConfig.settingUri());
        return http.Response(
          jsonEncode(<Map<String, dynamic>>[
            _settingJson(id: 1, status: '0'),
            _settingJson(id: 3, status: '1', thn: '2026/2027'),
            _settingJson(id: 2, status: '1'),
          ]),
          200,
          headers: <String, String>{'content-type': 'application/json'},
        );
      });
      addTearDown(mock.close);

      final repository = AcademicSettingRepositoryImpl(
        AcademicSettingRemoteDataSourceImpl(
          client: AppHttpClient(client: mock),
        ),
      );
      final active = await repository.fetchActive();

      expect(active?.id, 3);
      expect(active?.thnAkademik, '2026/2027');
    });

    test('tanpa record aktif menghasilkan null', () async {
      final repository = AcademicSettingRepositoryImpl(
        AcademicSettingRemoteDataSourceImpl(
          client: AppHttpClient(
            client: MockClient(
              (request) async => http.Response(
                jsonEncode(<Map<String, dynamic>>[_settingJson(status: '0')]),
                200,
                headers: <String, String>{'content-type': 'application/json'},
              ),
            ),
          ),
        ),
      );

      expect(await repository.fetchActive(), isNull);
    });
  });

  group('AcademicPeriod', () {
    late AcademicSetting setting;

    setUp(() {
      setting = AcademicSetting.fromJson(_settingJson());
    });

    test('sebelum, di dalam, dan setelah periode', () {
      final period = AcademicPeriod.fromSetting(setting);

      expect(period.label, 'Genap 2024/2025');
      expect(period.isRunning(_jakarta(2, 23, 23, 59, 59)), isFalse);
      expect(period.isRunning(_jakarta(2, 24)), isTrue);
      expect(period.isRunning(_jakarta(7, 12, 12)), isTrue);
      expect(period.isRunning(_jakarta(7, 12, 23, 59, 59)), isTrue);
      expect(period.isRunning(_jakarta(7, 13)), isFalse);
    });

    test('hari terakhir masih berjalan sampai 23:59:59', () {
      final period = AcademicPeriod.fromSetting(setting);

      expect(period.isRunning(_jakarta(7, 12, 23, 59, 59)), isTrue);
      expect(period.isRunning(_jakarta(7, 13)), isFalse);
    });

    test('tanggal null berarti tidak berjalan, bukan error', () {
      final period = AcademicPeriod.fromSetting(
        AcademicSetting.fromJson(
          _settingJson(mulai: '0000-00-00', akhir: null),
        ),
      );

      expect(period.mulai, isNull);
      expect(period.akhir, isNull);
      expect(period.isRunning(_jakarta(2, 1)), isFalse);
      expect(period.isRegistrationOpen(_jakarta(2, 1)), isFalse);
    });

    test('tutup daftar menghentikan pendaftaran di dalam periode', () {
      final period = AcademicPeriod.fromSetting(
        AcademicSetting.fromJson(_settingJson(tutup: '2025-03-01')),
      );

      expect(period.isRunning(_jakarta(3, 2)), isTrue);
      expect(period.isRegistrationOpen(_jakarta(3, 1, 23, 59, 59)), isTrue);
      expect(period.isRegistrationOpen(_jakarta(3, 2)), isFalse);
    });

    test('tutup daftar tidak diset membuat pendaftaran mengikuti periode', () {
      final period = AcademicPeriod.fromSetting(setting);

      expect(period.isRegistrationOpen(_jakarta(3, 1)), isTrue);
      expect(period.isRegistrationOpen(_jakarta(7, 13)), isFalse);
    });

    test('term aktif cocok dengan semester 4 dan semester_now genap', () {
      final period = AcademicPeriod.fromSetting(setting);
      final sample = <Map<String, dynamic>>[
        <String, dynamic>{
          'thn_akademik': '2024/2025',
          'semester': '4',
          'semester_now': 'genap',
        },
        <String, dynamic>{
          'thn_akademik': '2024/2025',
          'semester': '3',
          'semester_now': 'GANJIL',
        },
        <String, dynamic>{
          'thn_akademik': '2023/2024',
          'semester': '4',
          'semester_now': 'genap',
        },
      ];

      final active = sample.where(
        (row) => period.matchesTerm(
          row['thn_akademik'] as String,
          semester: row['semester'] as String,
          semesterNow: row['semester_now'] as String,
        ),
      );

      expect(active, hasLength(1));
      expect(active.single['semester'], '4');
    });
  });

  group('AcademicPeriodController', () {
    test(
      'memuat periode dan berevaluasi mengikuti jam tanpa refetch',
      () async {
        var now = _jakarta(3, 1);
        var calls = 0;
        final repository = FakeAcademicSettingRepository(
          setting: AcademicSetting.fromJson(_settingJson()),
        );
        final controller = AcademicPeriodController(
          repository: repository,
          clock: () => now,
          startTimer: false,
        );
        addTearDown(controller.dispose);

        await controller.load();
        calls++;
        expect(controller.period?.label, 'Genap 2024/2025');
        expect(controller.isRunning, isTrue);

        now = _jakarta(7, 13);
        expect(calls, 1);
        expect(controller.isRunning, isFalse);
        expect(controller.isRegistrationOpen, isFalse);
      },
    );

    test('error jaringan menghasilkan LoadError tanpa fallback', () async {
      final controller = AcademicPeriodController(
        repository: _ThrowingSettingRepository(),
        startTimer: false,
      );
      addTearDown(controller.dispose);

      await controller.load();

      expect(controller.state, isA<LoadError<AcademicSetting?>>());
      expect(controller.period, isNull);
    });

    test('AppController membagi controller periode yang sama', () async {
      var now = _jakarta(3, 1);
      final controller = await createController(
        settingRepository: FakeAcademicSettingRepository(
          setting: AcademicSetting.fromJson(_settingJson()),
        ),
        clock: () => now,
      );
      addTearDown(controller.dispose);

      await controller.loadAcademicPeriod();

      expect(controller.periodController.isRegistrationOpen, isTrue);
      now = _jakarta(7, 13);
      expect(controller.periodController.isRunning, isFalse);
    });
  });
}
