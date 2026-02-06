import 'dart:io';
import 'package:frp_gui_client/domain/entities/frp_config.dart';
import 'package:frp_gui_client/core/utils/toml_converter.dart';
import 'package:frp_gui_client/domain/repositories/config_repository.dart';

/// 配置导入导出用例
class ImportExportConfigUseCase {
  final ConfigRepository _repository;

  ImportExportConfigUseCase(this._repository);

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
  Future<FrpConfig> importConfig(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('文件不存在');
      }

      final content = await file.readAsString();
      final validationError = TomlConverter.validateToml(content);
      if (validationError != null) {
        throw Exception(validationError);
      }

      // 解析 TOML 并创建配置
      // 注意：这里简化处理，实际应该使用 toml 包解析
      final config = _parseTomlToConfig(content, filePath);
      return config;
    } catch (e) {
      throw Exception('导入配置失败: $e');
    }
  }

  /// 解析 TOML 内容为配置对象
  FrpConfig _parseTomlToConfig(String content, String filePath) {
    // 简化的解析逻辑，提取文件名作为配置名
    final fileName = filePath.split(Platform.pathSeparator).last;
    final configName = fileName.replaceAll('.toml', '');

    // 这里返回一个基本配置，实际应该完整解析 TOML
    // 由于完整的 TOML 解析较复杂，建议用户手动创建配置
    throw UnimplementedError(
      '完整的 TOML 导入功能开发中。\n'
      '当前请手动创建配置，或将此文件内容复制到配置编辑器中。',
    );
  }
}
