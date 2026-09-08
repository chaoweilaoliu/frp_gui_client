import 'dart:io';
import 'package:frp_gui_client/domain/entities/frp_config.dart';
import 'package:frp_gui_client/core/utils/toml_converter.dart';

/// 配置导入导出用例
class ImportExportConfigUseCase {
  /// 导出配置到 TOML 文件
  Future<void> exportConfig(FrpConfig config, String filePath) async {
    try {
      final tomlContent = TomlConverter.configToToml(config);
      final file = File(filePath);
      await file.writeAsString(tomlContent);
    } catch (e) {
      throw Exception('导出配置失败: $e');
    }
  }

  /// 从 TOML 文件导入配置
  ///
  /// 配置名默认取文件名（去掉 .toml 后缀）
  Future<FrpConfig> importConfig(String filePath) async {
    try {
      final file = File(filePath);
      if (!file.existsSync()) {
        throw Exception('文件不存在');
      }

      final content = await file.readAsString();
      final validationError = TomlConverter.validateToml(content);
      if (validationError != null) {
        throw Exception(validationError);
      }

      final fileName = filePath.split(Platform.pathSeparator).last;
      final configName = fileName.replaceAll('.toml', '');

      return TomlConverter.tomlToConfig(content, name: configName);
    } catch (e) {
      throw Exception('导入配置失败: $e');
    }
  }
}
