import 'package:bas/features/academic/academic_screen.dart';
import 'package:bas/features/academic/krs_screen.dart';
import 'package:bas/features/finance/data/repositories/finance_repository.dart';
import 'package:bas/features/krs/data/models/krs_model.dart';
import 'package:bas/features/krs/data/repositories/krs_repository.dart';
import 'package:bas/state/app_controller.dart';
import 'package:bas/state/app_session.dart';
import 'package:bas/state/session_storage.dart';
import 'package:bas/widgets/menu_icon_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_harness.dart';

const _storageKey = 'bas.session.v1';

AppSession _makeSession() => const AppSession(
  npm: demoNpm,
  fullName: 'Siti Aminah',
  email: 'siti.aminah@example.com',
  photoUrl: '',
  faculty: AppSession.demoFaculty,
  programStudi: 'TRM',
  phone: '081234567890',
  semester: AppSession.demoSemester,
  academicYear: '2023/2024',
  validUntil: AppSession.demoValidUntil,
);

class _EmptyKrsRepository implements KrsRepository {
  @override
  Future<List<KrsItem>> fetchByNpm(String npm) async => const <KrsItem>[];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(disableRuntimeFontFetching);

  group('AppSession JSON', () {
    test('roundtrip menyimpan seluruh field profil tanpa password', () {
      final session = _makeSession();
      final json = session.toJson();

      expect(json.containsKey('password'), isFalse);
      expect(json['npm'], demoNpm);

      final restored = AppSession.fromJson(json);
      expect(restored, isNotNull);
      expect(restored!.npm, session.npm);
      expect(restored.fullName, session.fullName);
      expect(restored.email, session.email);
      expect(restored.photoUrl, session.photoUrl);
      expect(restored.faculty, session.faculty);
      expect(restored.programStudi, session.programStudi);
      expect(restored.phone, session.phone);
      expect(restored.semester, session.semester);
      expect(restored.academicYear, session.academicYear);
      expect(restored.validUntil, session.validUntil);
    });

    test('field hilang atau tipe salah menghasilkan null', () {
      expect(AppSession.fromJson(<String, dynamic>{}), isNull);

      final wrongType = _makeSession().toJson()..['npm'] = 12523030;
      expect(AppSession.fromJson(wrongType), isNull);

      final missing = _makeSession().toJson()..remove('email');
      expect(AppSession.fromJson(missing), isNull);
    });
  });

  group('Penyimpanan sesi', () {
    test('JSON rusak dibersihkan dan dibaca sebagai null', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        _storageKey: '{json rusak',
      });
      final storage = SharedPreferencesSessionStorage();

      expect(await storage.read(), isNull);
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getString(_storageKey), isNull);
    });

    test(
      'restoreSession memakai sesi tersimpan tanpa error login lama',
      () async {
        final storage = FakeSessionStorage();
        await storage.write(_makeSession());
        final controller = await createController(sessionStorage: storage);
        addTearDown(controller.dispose);

        await controller.restoreSession();

        expect(controller.isLoggedIn, isTrue);
        expect(controller.session?.npm, demoNpm);
        expect(controller.loginState, LoginState.idle);
        expect(controller.loginError, isNull);
      },
    );

    test('restoreSession tanpa sesi dan data korup tetap aman', () async {
      final empty = await createController(
        sessionStorage: FakeSessionStorage(),
      );
      addTearDown(empty.dispose);
      await empty.restoreSession();
      expect(empty.isLoggedIn, isFalse);

      SharedPreferences.setMockInitialValues(<String, Object>{
        _storageKey: '{"npm": 123}',
      });
      final corrupt = await createController(
        sessionStorage: SharedPreferencesSessionStorage(),
      );
      addTearDown(corrupt.dispose);
      await corrupt.restoreSession();
      expect(corrupt.isLoggedIn, isFalse);

      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getString(_storageKey), isNull);
    });

    test('login menyimpan sesi dan logout menghapusnya', () async {
      final storage = FakeSessionStorage();
      final controller = await createController(sessionStorage: storage);
      addTearDown(controller.dispose);

      final outcome = await controller.login(demoNpm, demoPassword);
      expect(outcome, isA<LoginSuccess>());
      expect((await storage.read())?.npm, demoNpm);

      await controller.logout();
      expect(controller.isLoggedIn, isFalse);
      expect(controller.session, isNull);
      expect(await storage.read(), isNull);
    });
  });

  group('Widget badge dan dialog KRS', () {
    testWidgets('badge "!" tampil hanya bila diminta', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const Scaffold(
            body: MenuIconTile(
              icon: Icons.edit_note_outlined,
              label: 'KRS',
              showBadge: true,
            ),
          ),
        ),
      );
      expect(find.text('!'), findsOneWidget);

      await tester.pumpWidget(
        wrapWithTheme(
          const Scaffold(
            body: MenuIconTile(icon: Icons.edit_note_outlined, label: 'KRS'),
          ),
        ),
      );
      expect(find.text('!'), findsNothing);
    });

    testWidgets('tile KRS tertutup berbadge dan klik membuka dialog', (
      tester,
    ) async {
      final controller = await createController(
        financeRepository: FakeFinanceRepository(
          krsAccess: KrsAccess.unverifiable('Izin belum dapat diverifikasi.'),
        ),
      );
      addTearDown(controller.dispose);
      await controller.login(demoNpm, demoPassword);

      await tester.pumpWidget(
        wrapWithTheme(
          AcademicScreen(controller: controller, repository: fastRepository()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('!'), findsOneWidget);

      await tester.tap(find.text('KRS'));
      await tester.pumpAndSettle();

      expect(find.text('Akses KRS belum tersedia'), findsOneWidget);
      expect(find.text('Hubungi administrasi kampus.'), findsOneWidget);
      expect(find.text('OK'), findsOneWidget);
    });

    testWidgets('tombol AJUKAN KRS dapat diklik saat akses granted', (
      tester,
    ) async {
      final controller = await createController(
        financeRepository: FakeFinanceRepository(
          krsAccess: const KrsAccess(
            status: KrsAccessStatus.granted,
            message: 'Izin diberikan',
          ),
        ),
      );
      addTearDown(controller.dispose);
      await controller.login(demoNpm, demoPassword);

      await tester.pumpWidget(
        wrapWithTheme(
          KrsScreen(controller: controller, repository: _EmptyKrsRepository()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('AJUKAN KRS'), findsOneWidget);
      await tester.tap(find.text('AJUKAN KRS'));
      await tester.pumpAndSettle();

      expect(
        find.text('Pengajuan KRS belum tersedia di server.'),
        findsOneWidget,
      );
    });
  });
}
