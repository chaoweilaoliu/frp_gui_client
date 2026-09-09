// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'dart:io';
import 'package:frp_gui_client/domain/entities/frp_config.dart';
import 'package:frp_gui_client/core/errors/app_exceptions.dart';
import 'package:frp_gui_client/core/utils/toml_converter.dart';

/// 配置导入导出用例
class ImportExportConfigUseCase {
  /// 导出配置到 TOML 文件
  Future<void> exportConfig(FrpConfig config, String filePath) async {
    try {
      final tomlContent = TomlConverter.configToToml(config);
      final file = File(filePath);
      await file.writeAsString(tomlContent);
    } on AppException {
      rethrow;
    } catch (e) {
      throw StorageException('导出配置失败', tip: '请检查导出路径是否可写', cause: e);
    }
  }

  /// 从 TOML 文件导入配置
  ///
  /// 配置名默认取文件名（去掉 .toml 后缀）
  Future<FrpConfig> importConfig(String filePath) async {
    try {
      final file = File(filePath);
      if (!file.existsSync()) {
        throw const ConfigException('文件不存在', tip: '请确认文件路径');
      }

      final content = await file.readAsString();
      final validationError = TomlConverter.validateToml(content);
      if (validationError != null) {
        throw ConfigException('配置文件无效', tip: validationError);
      }

      final fileName = filePath.split(Platform.pathSeparator).last;
      final configName = fileName.replaceAll('.toml', '');

      return TomlConverter.tomlToConfig(content, name: configName);
    } on AppException {
      rethrow;
    } on FormatException catch (e) {
      throw ConfigException('TOML 解析失败', tip: e.message);
    } catch (e) {
      throw ConfigException('导入配置失败', cause: e);
    }
  }
}
