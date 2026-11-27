import '../../../../core/error/failure.dart';
import '../datasources/matkul_paket_remote_ds.dart';
import '../models/matkul_paket_model.dart';

/// Hasil pengajuan banyak mata kuliah.
///
/// [successfulKeys] dipakai UI untuk menandai baris yang sudah berhasil,
/// sehingga tidak diisi ulang saat pengguna mencoba sisa yang gagal.
class KrsSubmitResult {
  const KrsSubmitResult({
    required this.successCount,
    required this.successfulKeys,
    required this.failed,
  });

  final int successCount;
  final List<String> successfulKeys;
  final List<String> failed;

  bool get isFullSuccess => failed.isEmpty;

  String get message {
    if (isFullSuccess) {
      return '$successCount mata kuliah berhasil diajukan.';
    }
    final prefix = successCount == 0
        ? 'Pengajuan gagal.'
        : '$successCount mata kuliah berhasil diajukan.';
    return '$prefix Gagal: ${failed.join(', ')}.';
  }
}

/// Satu-satunya pintu data paket mata kuliah dan pengajuan KRS.
abstract class MatkulPaketRepository {
  Future<List<MatkulPaketItem>> fetchByNpm(String npm);

  Future<KrsSubmitResult> submit(List<MatkulPaketItem> items, String npm);
}

/// Memfilter NPM, menghapus duplikat, dan mengirim satu POST per mata kuliah.
class MatkulPaketRepositoryImpl implements MatkulPaketRepository {
  const MatkulPaketRepositoryImpl(this._remote);

  final MatkulPaketRemoteDataSource _remote;

  @override
  Future<List<MatkulPaketItem>> fetchByNpm(String npm) async {
    final trimmedNpm = npm.trim();
    if (trimmedNpm.isEmpty) {
      throw const InvalidRequestFailure(
        message: 'NPM tidak tersedia. Paket mata kuliah tidak dapat dimuat.',
      );
    }

    try {
      final records = await _remote.fetchByNpm(trimmedNpm);
      final filtered = records.where(
        (item) => item.npm.trim() == trimmedNpm && item.kdMatkul.isNotEmpty,
      );

      final byKey = <String, MatkulPaketItem>{};
      for (final item in filtered) {
        byKey.putIfAbsent(item.key, () => item);
      }

      final result = byKey.values.toList()..sort(_compare);
      return List<MatkulPaketItem>.unmodifiable(result);
    } on Failure {
      rethrow;
    } catch (error) {
      throw UnknownFailure(cause: error);
    }
  }

  @override
  Future<KrsSubmitResult> submit(
    List<MatkulPaketItem> items,
    String npm,
  ) async {
    final trimmedNpm = npm.trim();
    if (trimmedNpm.isEmpty) {
      throw const InvalidRequestFailure(
        message: 'NPM tidak tersedia. KRS tidak dapat diajukan.',
      );
    }

    final successfulKeys = <String>[];
    final failed = <String>[];

    for (final item in items) {
      try {
        await _remote.createKontrak(item, trimmedNpm);
        successfulKeys.add(item.key);
      } on Failure catch (failure) {
        failed.add('${item.kdMatkul}: ${failure.message}');
      } catch (error) {
        failed.add('${item.kdMatkul}: $error');
      }
    }

    return KrsSubmitResult(
      successCount: successfulKeys.length,
      successfulKeys: List<String>.unmodifiable(successfulKeys),
      failed: List<String>.unmodifiable(failed),
    );
  }

  static int _compare(MatkulPaketItem a, MatkulPaketItem b) {
    final year = a.thnAkademik.compareTo(b.thnAkademik);
    if (year != 0) return year;

    final semester = a.semester.compareTo(b.semester);
    if (semester != 0) return semester;

    return a.kdMatkul.compareTo(b.kdMatkul);
  }
}
