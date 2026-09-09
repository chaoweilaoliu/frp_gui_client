// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'dart:io';

/// 应用统一异常体系
///
/// 业务代码抛错时使用这里的类型而不是裸 `Exception`，保证：
/// 1. [toString] 只输出用户可读文案（不会出现 `Instance of 'Exception'`）
/// 2. 原始异常放在 [cause] 里仅用于日志，避免多层包装的套娃文案
/// 3. UI 层统一用 [errorMessage] 转换展示，不直接拼接异常对象
sealed class AppException implements Exception {
  const AppException(this.message, {this.tip, this.cause});

  /// 用户可读的错误描述
  final String message;

  /// 可选的操作建议，展示时追加在括号里
  final String? tip;

  /// 原始异常，仅用于日志排查
  final Object? cause;

  @override
  String toString() => message;
}

/// 配置相关：验证失败、导入格式错误、配置不存在
class ConfigException extends AppException {
  const ConfigException(super.message, {super.tip, super.cause});
}

/// 连接/进程相关：启动失败、已在运行、停止失败
class ConnectionException extends AppException {
  const ConnectionException(super.message, {super.tip, super.cause});
}

/// 本地存储相关：Hive 读写、配置文件写入、日志导出
class StorageException extends AppException {
  const StorageException(super.message, {super.tip, super.cause});
}

/// frpc 二进制相关：文件缺失、损坏
class BinaryException extends AppException {
  const BinaryException(super.message, {super.tip, super.cause});
}

/// 把任意异常转成给用户看的文案
///
/// AppException 使用自身文案；常见平台异常给出友好描述；
/// 其余一律兜底，不把原始异常串直接暴露给用户
String errorMessage(Object error) {
  switch (error) {
    case AppException e:
      return e.tip == null ? e.message : '${e.message}（${e.tip}）';
    case FormatException e:
      return '文件格式不正确: ${e.message}';
    case PathNotFoundException _:
      return '文件或目录不存在';
    case FileSystemException _:
      return '文件读写失败';
    default:
      return '发生未知错误，详情请查看日志';
  }
}
