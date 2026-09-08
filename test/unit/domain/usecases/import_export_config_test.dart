import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:frp_gui_client/core/errors/app_exceptions.dart';
import 'package:frp_gui_client/domain/usecases/import_export_config.dart';

void main() {
  late ImportExportConfigUseCase useCase;
  late Directory tempDir;

  setUp(() {
    useCase = ImportExportConfigUseCase();
    tempDir = Directory.systemTemp.createTempSync('frp_import_test');
  });

  tearDown(() {
    tempDir.deleteSync(recursive: true);
  });

  test('导入不存在的文件抛 ConfigException 而非裸异常', () {
    expect(
      () => useCase.importConfig('${tempDir.path}${Platform.pathSeparator}nope.toml'),
      throwsA(
        isA<ConfigException>().having((e) => e.message, 'message', '文件不存在'),
      ),
    );
  });

  test('导入语法错误的 TOML 抛 ConfigException', () async {
    final file = File('${tempDir.path}${Platform.pathSeparator}bad.toml');
    file.writeAsStringSync('this is not [valid toml ===');

    expect(
      () => useCase.importConfig(file.path),
      throwsA(
        // 语法错误在校验阶段被拦截，tip 里带具体原因
        isA<ConfigException>()
            .having((e) => e.message, 'message', '配置文件无效')
            .having((e) => e.tip, 'tip', isNotNull),
      ),
    );
  });

  test('导入缺少 serverAddr 的配置抛 ConfigException', () async {
    final file = File('${tempDir.path}${Platform.pathSeparator}noserver.toml');
    file.writeAsStringSync('serverPort = 7000\n');

    expect(
      () => useCase.importConfig(file.path),
      throwsA(isA<ConfigException>()),
    );
  });
}
