import 'package:flutter/foundation.dart';

import '../../../core/error/failure.dart';
import '../../../shared/matkul_reference.dart';
import '../../setting/domain/academic_period.dart';
import '../data/models/matkul_paket_model.dart';
import '../data/repositories/matkul_paket_repository.dart';

/// Baris paket mata kuliah yang ditampilkan pada form pengajuan.
class KrsSubmissionItem {
  const KrsSubmissionItem({
    required this.package,
    required this.alreadySubmitted,
  });

  final MatkulPaketItem package;
  final bool alreadySubmitted;

  String get key => package.key;

  String get nama {
    final info = MatkulReference.find(package.kdMatkul);
    return info?.nama ?? package.kdMatkul;
  }

  String get sksLabel {
    final info = MatkulReference.find(package.kdMatkul);
    return info == null ? 'SKS belum tersedia' : '${info.sks} SKS';
  }
}

/// State form pengajuan KRS.
sealed class KrsSubmissionState {
  const KrsSubmissionState();
}

class KrsSubmissionLoading extends KrsSubmissionState {
  const KrsSubmissionLoading();
}

class KrsSubmissionLoaded extends KrsSubmissionState {
  const KrsSubmissionLoaded(this.items, this.selected);

  final List<KrsSubmissionItem> items;
  final Set<String> selected;
}

class KrsSubmissionError extends KrsSubmissionState {
  const KrsSubmissionError(this.message);

  final String message;
}

/// ViewModel form pengajuan KRS berbasis periode aktif dari `/setting`.
class KrsSubmissionController extends ChangeNotifier {
  KrsSubmissionController({
    required this.repository,
    required this.npm,
    this.period,
    Set<String>? submittedKeys,
    DateTime Function()? clock,
  }) {
    _submittedKeys = <String>{...?submittedKeys};
    _clock = clock ?? DateTime.now;
  }

  final MatkulPaketRepository repository;
  final String npm;
  final AcademicPeriod? period;

  late final Set<String> _submittedKeys;
  late final DateTime Function() _clock;

  KrsSubmissionState _state = const KrsSubmissionLoading();
  List<KrsSubmissionItem> _items = const <KrsSubmissionItem>[];
  Set<String> _selected = const <String>{};
  bool _submitting = false;
  bool _disposed = false;

  KrsSubmissionState get state => _state;
  bool get isSubmitting => _submitting;

  bool get registrationOpen => period?.isRegistrationOpen(_clock()) ?? false;

  bool get canSubmit =>
      registrationOpen && _selected.isNotEmpty && !_submitting;

  Future<void> load({bool force = false}) async {
    if (_submitting) return;
    _setState(const KrsSubmissionLoading());

    try {
      final records = await repository.fetchByNpm(npm);
      if (period == null) {
        _items = const <KrsSubmissionItem>[];
        _selected = const <String>{};
        _setState(const KrsSubmissionError('Periode akademik belum tersedia.'));
        return;
      }

      final packages = records.where(matchesPeriod).toList()
        ..sort(
          (a, b) =>
              a.thnAkademik.compareTo(b.thnAkademik) +
              a.semester.compareTo(b.semester) +
              a.kdMatkul.compareTo(b.kdMatkul),
        );
      _items = packages
          .map(
            (item) => KrsSubmissionItem(
              package: item,
              alreadySubmitted: _submittedKeys.contains(item.key),
            ),
          )
          .toList(growable: false);
      _selected = const <String>{};
      _emitLoaded();
    } on Failure catch (failure) {
      _items = const <KrsSubmissionItem>[];
      _selected = const <String>{};
      _setState(KrsSubmissionError(failure.message));
    } catch (error) {
      debugPrint('[KRS] Paket mata kuliah gagal dimuat: $error');
      _items = const <KrsSubmissionItem>[];
      _selected = const <String>{};
      _setState(
        const KrsSubmissionError(
          'Paket mata kuliah tidak dapat dimuat. Coba lagi.',
        ),
      );
    }
  }

  /// Filter sesuai kontrak: tahun akademik dan `semester_now` harus sama
  /// dengan record `/setting` aktif (tanpa peduli huruf besar/kecil).
  bool matchesPeriod(MatkulPaketItem item) {
    final current = period;
    if (current == null) return false;

    final expectedYear = current.thnAkademik.trim().toLowerCase();
    final actualYear = item.thnAkademik.trim().toLowerCase();
    if (expectedYear.isEmpty || actualYear != expectedYear) return false;

    final expectedSemester = AcademicPeriod.normalizeSemester(current.semester);
    if (expectedSemester.isEmpty) return false;

    return AcademicPeriod.normalizeSemester(item.semesterNow) ==
        expectedSemester;
  }

  void toggle(String key) {
    if (_submitting || !registrationOpen) return;

    KrsSubmissionItem? target;
    for (final item in _items) {
      if (item.key == key) {
        target = item;
        break;
      }
    }
    if (target == null || target.alreadySubmitted) return;

    final next = <String>{..._selected};
    if (!next.remove(key)) next.add(key);
    _selected = Set<String>.unmodifiable(next);
    _emitLoaded();
  }

  Future<KrsSubmitResult?> submit() async {
    if (_submitting || !registrationOpen || _selected.isEmpty) return null;

    final chosen = _items
        .where((item) => _selected.contains(item.key))
        .map((item) => item.package)
        .toList(growable: false);
    if (chosen.isEmpty) return null;

    _submitting = true;
    _emitLoaded();

    try {
      final result = await repository.submit(chosen, npm);
      final succeeded = result.successfulKeys.toSet();
      _submittedKeys.addAll(succeeded);
      _selected = Set<String>.unmodifiable(
        _selected.where((key) => !succeeded.contains(key)),
      );
      _items = _items
          .map(
            (item) => item.alreadySubmitted || succeeded.contains(item.key)
                ? KrsSubmissionItem(
                    package: item.package,
                    alreadySubmitted: true,
                  )
                : item,
          )
          .toList(growable: false);
      _emitLoaded();
      return result;
    } on Failure catch (failure) {
      _setState(KrsSubmissionError(failure.message));
      return null;
    } finally {
      _submitting = false;
      if (!_disposed) notifyListeners();
    }
  }

  void _emitLoaded() {
    _setState(
      KrsSubmissionLoaded(
        List<KrsSubmissionItem>.unmodifiable(_items),
        Set<String>.unmodifiable(_selected),
      ),
    );
  }

  void _setState(KrsSubmissionState next) {
    if (_disposed) return;
    _state = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
