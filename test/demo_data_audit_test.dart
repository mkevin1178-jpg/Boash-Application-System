import 'dart:io';

import 'package:bas/data/demo_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final root = Directory.current.path;
  String source(String relativePath) => File(
    '$root${Platform.pathSeparator}${relativePath.replaceAll('/', Platform.pathSeparator)}',
  ).readAsStringSync();

  test('DemoData berisi data contoh yang konsisten', () {
    expect(DemoData.universityName, contains('BAS'));
    expect(
      DemoData.courses.every((course) => course.code.startsWith('MK-')),
      isTrue,
    );
    expect(
      DemoData.courses.map((course) => course.code).toSet().length,
      DemoData.courses.length,
    );
    expect(DemoData.nim, isNot('Kevin Pratama'));
  });

  test('tidak ada identitas hardcode atau fallback nilai demo di lib', () {
    final files = Directory('$root${Platform.pathSeparator}lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

    expect(files, isNotEmpty);
    for (final file in files) {
      final text = file.readAsStringSync();
      expect(text, isNot(contains('Kevin Pratama')), reason: file.path);
      expect(text, isNot(contains('fetchApiGrades')), reason: file.path);
      expect(text, isNot(contains('fetchDhsGrades')), reason: file.path);
      expect(
        text,
        isNot(contains('services/nilai_api.dart')),
        reason: file.path,
      );
    }
  });

  test('layar yang memakai data demo memasang penanda demo', () {
    const paths = <String>[
      'lib/features/auth/login_screen.dart',
      'lib/features/dashboard/dashboard_screen.dart',
      'lib/features/academic/academic_screen.dart',
      'lib/features/academic/assignments_screen.dart',
      'lib/features/academic/assignment_detail_screen.dart',
      'lib/features/academic/materials_screen.dart',
      'lib/features/academic/attendance_screen.dart',
      'lib/features/academic/qr_scan_result_sheet.dart',
      'lib/features/academic/ktm_screen.dart',
      'lib/features/academic/dhs_screen.dart',
      'lib/features/academic/krs_screen.dart',
      'lib/features/nilai/presentation/nilai_list_screen.dart',
      'lib/features/announcements/announcements_screen.dart',
      'lib/features/announcements/announcement_detail_screen.dart',
      'lib/features/profile/profile_screen.dart',
      'lib/features/profile/settings_screen.dart',
      'lib/features/schedule/schedule_screen.dart',
    ];

    for (final path in paths) {
      final text = source(path);
      expect(
        text.contains('DemoNote') || text.contains('DemoNotice'),
        isTrue,
        reason: '$path wajib memberi label demo',
      );
    }
  });
}
