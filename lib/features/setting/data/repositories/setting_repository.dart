import '../../../../core/error/failure.dart';
import '../datasources/setting_remote_ds.dart';
import '../models/setting_model.dart';

abstract class AcademicSettingRepository {
  /// Mengembalikan `null` bila tidak ada record aktif.
  Future<AcademicSetting?> fetchActive();
}

class AcademicSettingRepositoryImpl implements AcademicSettingRepository {
  const AcademicSettingRepositoryImpl(this._remote);

  final AcademicSettingRemoteDataSource _remote;

  @override
  Future<AcademicSetting?> fetchActive() async {
    try {
      final records = await _remote.fetchAll();
      final active = records.where((item) => item.isActive).toList()
        ..sort((a, b) => a.id.compareTo(b.id));
      if (active.isEmpty) return null;
      return active.last;
    } on Failure {
      rethrow;
    } catch (error) {
      throw UnknownFailure(cause: error);
    }
  }
}
