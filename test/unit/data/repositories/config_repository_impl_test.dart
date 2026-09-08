import 'package:flutter_test/flutter_test.dart';
import 'package:frp_gui_client/core/errors/app_exceptions.dart';
import 'package:frp_gui_client/data/datasources/local/hive_config_datasource.dart';
import 'package:frp_gui_client/data/models/frp_config_model.dart';
import 'package:frp_gui_client/data/repositories/config_repository_impl.dart';

/// 按注入的工厂抛错的假数据源，用于验证仓储层的异常包装行为
class _ThrowingDatasource extends HiveConfigDatasource {
  _ThrowingDatasource(this.errorFactory);

  final Object Function() errorFactory;

  @override
  Future<List<FrpConfigModel>> getAllConfigs() async => throw errorFactory();
}

void main() {
  test('数据源抛未知异常时包装为 StorageException 并保留 cause', () {
    final repo = ConfigRepositoryImpl(
      _ThrowingDatasource(() => Exception('hive locked')),
    );

    expect(
      () => repo.getAllConfigs(),
      throwsA(
        isA<StorageException>()
            .having((e) => e.message, 'message', '读取配置列表失败')
            .having((e) => e.cause.toString(), 'cause', 'Exception: hive locked'),
      ),
    );
  });

  test('数据源抛 AppException 时原样穿透不重复包装', () {
    const original = ConfigException('配置不存在或已删除');
    final repo = ConfigRepositoryImpl(_ThrowingDatasource(() => original));

    expect(
      () => repo.getAllConfigs(),
      throwsA(same(original)),
    );
  });
}
