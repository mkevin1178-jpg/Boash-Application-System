import 'dart:convert';

import 'package:bas/core/error/failure.dart';
import 'package:bas/core/network/http_client.dart';
import 'package:bas/features/academic/krs_submission_screen.dart';
import 'package:bas/features/krs/data/datasources/matkul_paket_remote_ds.dart';
import 'package:bas/features/krs/data/models/matkul_paket_model.dart';
import 'package:bas/features/krs/presentation/krs_submission_controller.dart';
import 'package:bas/features/setting/data/models/setting_model.dart';
import 'package:bas/features/setting/domain/academic_period.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/test_harness.dart';

void main() {
  MatkulPaketItem paket({
    required String kode,
    String npm = demoNpm,
    String tahun = '2024/2025',
    int semester = 2,
    String semesterNow = 'genap',
  }) {
    return MatkulPaketItem(
      id: 11,
      npm: npm,
      kdMatkul: kode,
      kdKelas: 'A',
      thnAkademik: tahun,
      semester: semester,
      thnAkademikNow: '2024/2025',
      semesterNow: semesterNow,
      groupIdNonreg: 0,
      statusRaw: 0,
    );
  }

  AcademicPeriod periodeAktif() {
    return AcademicPeriod.fromSetting(
      AcademicSetting.fromJson(<String, dynamic>{
        'id': 1,
        'status': '1',
        'thn_akademik': '2024/2025',
        'semester': 'genap',
        'tanggal_mulai_efektif': '2025-02-24',
        'tanggal_akhir_efektif': '2025-07-12',
      }),
    );
  }

  test('MatkulPaketItem membuat payload kontrak persis sesuai API', () {
    final item = MatkulPaketItem.fromJson(<String, dynamic>{
      'id': '23',
      'npm': demoNpm,
      'kd_matkul': 'IF501',
      'kd_kelas': 'B',
      'thn_akademik': '2024/2025',
      'semester': '4',
      'thn_akademik_now': '2024/2025',
      'semester_now': 'GENAP',
      'group_id_nonreg': 7,
      'status': 1,
      'tahun': 'tahun 991',
      'tri_semester': null,
    });

    expect(item.id, 23);
    expect(item.semester, 4);
    expect(item.thnAkademikNow, '2024/2025');
    expect(item.key, 'IF501#2024/2025#4');
    expect(item.toKontrakPayload(' $demoNpm '), <String, dynamic>{
      'npm': demoNpm,
      'kd_matkul': 'IF501',
      'kd_kelas': 'B',
      'thn_akademik': '2024/2025',
      'semester': 4,
      'thn_akademik_now': '2024/2025',
      'semester_now': 'GENAP',
      'group_id_nonreg': 0,
      'status': 0,
    });
  });

  test('data source memakai GET matkul_paket dan POST kontrak_mk', () async {
    final mock = MockClient((request) async {
      if (request.method == 'GET') {
        expect(request.url.host, '6adab9277512f497b30020ef.mockapi.io');
        expect(request.url.path, '/matkul_paket');
        expect(request.url.queryParameters['npm'], demoNpm);
        return http.Response(
          jsonEncode(<Map<String, dynamic>>[
            <String, dynamic>{
              'id': 1,
              'npm': demoNpm,
              'kd_matkul': 'IF501',
              'kd_kelas': 'A',
              'thn_akademik': '2024/2025',
              'semester': 2,
              'thn_akademik_now': '2024/2025',
              'semester_now': 'genap',
            },
          ]),
          200,
          headers: <String, String>{'content-type': 'application/json'},
        );
      }

      expect(request.method, 'POST');
      expect(request.url.host, '6adab9277512f497b30020ef.mockapi.io');
      expect(request.url.path, '/kontrak_mk');
      expect(
        jsonDecode(request.body) as Map<String, dynamic>,
        <String, dynamic>{
          'npm': demoNpm,
          'kd_matkul': 'IF501',
          'kd_kelas': 'A',
          'thn_akademik': '2024/2025',
          'semester': 2,
          'thn_akademik_now': '2024/2025',
          'semester_now': 'genap',
          'group_id_nonreg': 0,
          'status': 0,
        },
      );
      return http.Response(
        '{}',
        201,
        headers: <String, String>{'content-type': 'application/json'},
      );
    });
    addTearDown(mock.close);

    final dataSource = MatkulPaketRemoteDataSourceImpl(
      client: AppHttpClient(client: mock),
    );
    final rows = await dataSource.fetchByNpm(demoNpm);
    expect(rows, hasLength(1));
    await dataSource.createKontrak(rows.single, demoNpm);
  });

  test('POST non-2xx dianggap gagal, bukan sukses', () async {
    final mock = MockClient(
      (_) async => http.Response('{"error":"gagal"}', 500),
    );
    addTearDown(mock.close);

    final dataSource = MatkulPaketRemoteDataSourceImpl(
      client: AppHttpClient(client: mock),
    );
    expect(
      dataSource.createKontrak(paket(kode: 'IF501'), demoNpm),
      throwsA(isA<ServerFailure>()),
    );
  });

  test(
    'form hanya menampilkan periode aktif dan menandai yang diajukan',
    () async {
      final controller = KrsSubmissionController(
        repository: FakeMatkulPaketRepository(
          records: <MatkulPaketItem>[
            paket(kode: 'IF501'),
            paket(kode: 'GC302', semesterNow: 'GENAP'),
            paket(kode: 'GC327', tahun: '2023/2024', semesterNow: 'ganjil'),
            paket(kode: 'IF999', npm: '99999999'),
          ],
        ),
        npm: demoNpm,
        period: periodeAktif(),
        submittedKeys: const <String>{'GC302#2024/2025#2'},
        clock: () => DateTime.utc(2025, 3, 1),
      );
      addTearDown(controller.dispose);

      await controller.load();
      final state = controller.state as KrsSubmissionLoaded;
      expect(state.items.map((item) => item.key), <String>[
        'GC302#2024/2025#2',
        'IF501#2024/2025#2',
      ]);
      expect(state.items.first.alreadySubmitted, isTrue);
      expect(state.items.last.alreadySubmitted, isFalse);

      controller.toggle(state.items.first.key);
      expect((controller.state as KrsSubmissionLoaded).selected, isEmpty);

      controller.toggle(state.items.last.key);
      expect((controller.state as KrsSubmissionLoaded).selected, <String>{
        'IF501#2024/2025#2',
      });
    },
  );

  test('pengajuan sebagian gagal tidak mengirim ulang yang sukses', () async {
    final repository = FakeMatkulPaketRepository(
      records: <MatkulPaketItem>[
        paket(kode: 'IF501'),
        paket(kode: 'IF503'),
      ],
      failCodes: const <String>{'IF503'},
    );
    final controller = KrsSubmissionController(
      repository: repository,
      npm: demoNpm,
      period: periodeAktif(),
      clock: () => DateTime.utc(2025, 3, 1),
    );
    addTearDown(controller.dispose);

    await controller.load();
    controller.toggle('IF501#2024/2025#2');
    controller.toggle('IF503#2024/2025#2');

    final firstSubmit = controller.submit();
    final secondTap = await controller.submit();
    expect(secondTap, isNull);

    final result = await firstSubmit;
    expect(result, isNotNull);
    expect(result!.successCount, 1);
    expect(result.failed, hasLength(1));
    expect(repository.submittedPayloads, hasLength(2));

    final state = controller.state as KrsSubmissionLoaded;
    expect(state.selected, <String>{'IF503#2024/2025#2'});
    expect(
      state.items
          .singleWhere((item) => item.key == 'IF501#2024/2025#2')
          .alreadySubmitted,
      isTrue,
    );
  });

  testWidgets('form menonaktifkan tombol saat periode sudah ditutup', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapWithTheme(
        KrsSubmissionScreen(
          npm: demoNpm,
          period: periodeAktif(),
          submittedKeys: const <String>{},
          repository: FakeMatkulPaketRepository(
            records: <MatkulPaketItem>[paket(kode: 'IF501')],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ditutup'), findsOneWidget);
    expect(find.text('Pendaftaran KRS sudah ditutup.'), findsOneWidget);
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton).last).onPressed,
      isNull,
    );
  });
}
