import '../../../../core/config/api_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/network/api_fetcher.dart';
import '../../../../core/network/http_client.dart';
import '../models/matkul_paket_model.dart';

/// Kontrak data paket mata kuliah dan pengajuan kontrak baru.
abstract class MatkulPaketRemoteDataSource {
  Future<List<MatkulPaketItem>> fetchByNpm(String npm);

  Future<void> createKontrak(MatkulPaketItem item, String npm);
}

/// Implementasi HTTP untuk `GET /matkul_paket` dan `POST /kontrak_mk`.
class MatkulPaketRemoteDataSourceImpl implements MatkulPaketRemoteDataSource {
  MatkulPaketRemoteDataSourceImpl({AppHttpClient? client})
    : _api = ApiFetcher(client ?? AppHttpClient());

  final ApiFetcher _api;

  @override
  Future<List<MatkulPaketItem>> fetchByNpm(String npm) async {
    final trimmed = npm.trim();
    if (trimmed.isEmpty) {
      throw const InvalidRequestFailure(
        message: 'NPM tidak tersedia. Paket mata kuliah tidak dapat dimuat.',
      );
    }

    final rows = await _api.fetchList(
      ApiConfig.matkulPaketUri(trimmed),
      'paket mata kuliah',
    );
    return rows.map(MatkulPaketItem.fromJson).toList(growable: false);
  }

  @override
  Future<void> createKontrak(MatkulPaketItem item, String npm) async {
    final trimmed = npm.trim();
    if (trimmed.isEmpty) {
      throw const InvalidRequestFailure(
        message: 'NPM tidak tersedia. KRS tidak dapat diajukan.',
      );
    }

    await _api.postMap(
      ApiConfig.postUri(ApiConfig.kontrakMkPath),
      item.toKontrakPayload(trimmed),
      'pengajuan KRS',
    );
  }
}
