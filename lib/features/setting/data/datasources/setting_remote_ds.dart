import '../../../../core/config/api_config.dart';
import '../../../../core/network/api_fetcher.dart';
import '../../../../core/network/http_client.dart';
import '../models/setting_model.dart';

abstract class AcademicSettingRemoteDataSource {
  Future<List<AcademicSetting>> fetchAll();
}

class AcademicSettingRemoteDataSourceImpl
    implements AcademicSettingRemoteDataSource {
  AcademicSettingRemoteDataSourceImpl({AppHttpClient? client})
    : _api = ApiFetcher(client ?? AppHttpClient());

  final ApiFetcher _api;

  @override
  Future<List<AcademicSetting>> fetchAll() async {
    final rows = await _api.fetchList(ApiConfig.settingUri(), 'pengaturan');
    return rows.map(AcademicSetting.fromJson).toList(growable: false);
  }
}
