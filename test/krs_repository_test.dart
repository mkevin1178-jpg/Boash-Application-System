import 'dart:convert';

import 'package:bas/core/network/http_client.dart';
import 'package:bas/features/krs/data/datasources/krs_remote_ds.dart';
import 'package:bas/features/krs/data/models/krs_model.dart';
import 'package:bas/features/krs/data/repositories/krs_repository.dart';
import 'package:bas/features/krs/presentation/krs_controller.dart';
import 'package:bas/features/setting/data/models/setting_model.dart';
import 'package:bas/features/setting/domain/academic_period.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/test_harness.dart';

void main() {
  test('KrsItem parse id int/string dan abaikan field sampah', () {
    final intId = KrsItem.fromJson(<String, dynamic>{
      'id': 119308,
      'npm': ' $demoNpm ',
      'kd_matkul': 'GC327',
      'kd_kelas': 'A',
      'thn_akademik': '2024/2025',
      'semester': '1',
      'status': 1,
      'tahun': 'tahun 119327',
      'tri_semester': null,
    });
    final stringId = KrsItem.fromJson(<String, dynamic>{
      'id': '119317',
      'npm': demoNpm,
      'kd_matkul': 'IF503',
      'kd_kelas': 'B',
      'thn_akademik': '2024/2025',
      'semester': 5,
      'status': '0',
    });

    expect(intId.id, 119308);
    expect(intId.npm, demoNpm);
    expect(intId.statusRaw, 1);
    expect(stringId.id, 119317);
    expect(stringId.semester, 5);
    expect(stringId.statusRaw, 0);
  });

  test('data source memakai Host A, path /kontrak_mk, dan query NPM', () async {
    final mock = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.host, '6adab9277512f497b30020ef.mockapi.io');
      expect(request.url.path, '/kontrak_mk');
      expect(request.url.queryParameters['npm'], demoNpm);

      return http.Response(
        jsonEncode(<Map<String, dynamic>>[
          <String, dynamic>{
            'id': '3',
            'npm': demoNpm,
            'kd_matkul': 'GC327',
            'kd_kelas': 'A',
            'thn_akademik': '2023/2024',
            'semester': '1',
            'semester_now': '5',
            'status': '0',
          },
        ]),
        200,
        headers: <String, String>{'content-type': 'application/json'},
      );
    });
    addTearDown(mock.close);

    final datasource = KrsRemoteDataSourceImpl(
      client: AppHttpClient(client: mock),
    );
    final records = await datasource.fetchByNpm(demoNpm);

    expect(records, hasLength(1));
    expect(records.single.id, 3);
    expect(records.single.semester, 1);
    expect(records.single.statusRaw, 0);
  });

  test('repository memfilter NPM, dedupe, dan mengurutkan KRS', () async {
    final mock = MockClient((request) async {
      return http.Response(
        jsonEncode(<Map<String, dynamic>>[
          // Duplikat kode+years+semester yang sama. Semua status 1:
          // pilih id numerik terkecil (9), bukan 20.
          <String, dynamic>{
            'id': 20,
            'npm': demoNpm,
            'kd_matkul': 'GC302',
            'thn_akademik': '2024/2025',
            'semester': '1',
            'status': 1,
            'tahun': 'tahun 119327',
            'tri_semester': null,
          },
          <String, dynamic>{
            'id': '9',
            'npm': demoNpm,
            'kd_matkul': 'GC302',
            'thn_akademik': '2024/2025',
            'semester': '1',
            'status': '1',
          },
          // Status 0 tidak boleh mengalahkan status 1.
          <String, dynamic>{
            'id': 2,
            'npm': demoNpm,
            'kd_matkul': 'GC302',
            'thn_akademik': '2024/2025',
            'semester': '1',
            'status': 0,
          },
          // Dua status 0: pilih id terkecil (1).
          <String, dynamic>{
            'id': '3',
            'npm': demoNpm,
            'kd_matkul': 'GC327',
            'thn_akademik': '2023/2024',
            'semester': '1',
            'status': '0',
          },
          <String, dynamic>{
            'id': '1',
            'npm': demoNpm,
            'kd_matkul': 'GC327',
            'thn_akademik': '2023/2024',
            'semester': '1',
            'status': '0',
          },
          <String, dynamic>{
            'id': 7,
            'npm': demoNpm,
            'kd_matkul': 'IF501',
            'thn_akademik': '2024/2025',
            'semester': '2',
            'status': 0,
          },
          // IF503 kelas A dan B adalah duplikat kunci. Status 1 (B) menang.
          <String, dynamic>{
            'id': 10,
            'npm': demoNpm,
            'kd_matkul': 'IF503',
            'kd_kelas': 'A',
            'thn_akademik': '2024/2025',
            'semester': '5',
            'status': 0,
          },
          <String, dynamic>{
            'id': 11,
            'npm': demoNpm,
            'kd_matkul': 'IF503',
            'kd_kelas': 'B',
            'thn_akademik': '2024/2025',
            'semester': '5',
            'status': 1,
          },
          // NPM lain harus dibuang walau endpoint mengembalikannya.
          <String, dynamic>{
            'id': 4,
            'npm': '99999999',
            'kd_matkul': 'GC311',
            'thn_akademik': '2023/2024',
            'semester': '1',
            'status': 1,
          },
        ]),
        200,
        headers: <String, String>{'content-type': 'application/json'},
      );
    });
    addTearDown(mock.close);

    final repository = KrsRepositoryImpl(
      KrsRemoteDataSourceImpl(client: AppHttpClient(client: mock)),
    );
    final records = await repository.fetchByNpm(' $demoNpm ');

    expect(records.map((item) => item.kdMatkul), <String>[
      'GC327',
      'GC302',
      'IF501',
      'IF503',
    ]);
    expect(records.map((item) => item.id), <int>[1, 9, 7, 11]);
    expect(records.every((item) => item.npm == demoNpm), isTrue);
  });

  test('periode aktif dari setting ditaruh di atas riwayat KRS', () async {
    final period = AcademicPeriod.fromSetting(
      AcademicSetting.fromJson(<String, dynamic>{
        'id': 1,
        'status': '1',
        'thn_akademik': '2024/2025',
        'semester': 'genap',
      }),
    );
    final older = KrsItem(
      id: 1,
      npm: demoNpm,
      kdMatkul: 'GC327',
      kdKelas: 'A',
      thnAkademik: '2023/2024',
      semester: 1,
      semesterNow: '3',
      statusRaw: 0,
    );
    final active = KrsItem(
      id: 2,
      npm: demoNpm,
      kdMatkul: 'IF501',
      kdKelas: 'B',
      thnAkademik: '2024/2025',
      semester: 4,
      semesterNow: 'genap',
      statusRaw: 0,
    );
    final controller = KrsController(
      repository: _FakeKrsRepository(<KrsItem>[older, active]),
      npm: demoNpm,
    );
    addTearDown(controller.dispose);

    await controller.load();
    expect(
      (controller.state as KrsLoaded).groups.map((group) => group.thnAkademik),
      <String>['2023/2024', '2024/2025'],
    );

    controller.setPeriod(period);
    expect(
      (controller.state as KrsLoaded).groups.map((group) => group.thnAkademik),
      <String>['2024/2025', '2023/2024'],
    );
  });
}

class _FakeKrsRepository implements KrsRepository {
  const _FakeKrsRepository(this.items);

  final List<KrsItem> items;

  @override
  Future<List<KrsItem>> fetchByNpm(String npm) async => items;
}
