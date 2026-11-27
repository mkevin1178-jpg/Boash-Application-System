import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/load_state.dart';
import '../data/models/setting_model.dart';
import '../data/repositories/setting_repository.dart';
import '../domain/academic_period.dart';

/// Pengelola periode akademik realtime dari `GET /setting`.
///
/// Jam diinjeksi supaya status berjalan/pendaftaran dapat dites tanpa
/// bergantung pada waktu perangkat. Timer hanya mengevaluasi ulang status,
/// bukan memanggil ulang API.
class AcademicPeriodController extends ChangeNotifier {
  AcademicPeriodController({
    required this.repository,
    DateTime Function()? clock,
    bool startTimer = true,
  }) : _clock = clock ?? DateTime.now {
    if (startTimer) {
      _timer = Timer.periodic(const Duration(minutes: 1), (_) => _notify());
    }
  }

  final AcademicSettingRepository repository;
  final DateTime Function() _clock;

  Timer? _timer;
  bool _disposed = false;
  bool _running = false;
  LoadState<AcademicSetting?> _state = const LoadIdle<AcademicSetting?>();

  LoadState<AcademicSetting?> get state => _state;

  /// Periode tersedia hanya bila record aktif berhasil dimuat.
  AcademicPeriod? get period {
    final current = _state;
    if (current is! LoadSuccess<AcademicSetting?>) return null;
    final setting = current.data;
    if (setting == null) return null;
    return AcademicPeriod.fromSetting(setting, clock: _clock);
  }

  bool get isRunning => period?.isRunning(_clock()) ?? false;

  bool get isRegistrationOpen => period?.isRegistrationOpen(_clock()) ?? false;

  /// Memuat ulang data. [force] dipakai pull-to-refresh dan saat foreground.
  Future<void> load({bool force = false}) async {
    if (_running && !force) return;
    _running = true;
    _setState(const LoadLoading<AcademicSetting?>());
    try {
      final setting = await repository.fetchActive();
      _setState(LoadSuccess<AcademicSetting?>(setting));
    } catch (error) {
      final message = error.toString();
      _setState(
        LoadError<AcademicSetting?>(
          message.startsWith('Exception: ')
              ? message.substring('Exception: '.length)
              : message,
        ),
      );
    } finally {
      _running = false;
    }
  }

  void _setState(LoadState<AcademicSetting?> next) {
    if (_disposed) return;
    _state = next;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }
}
