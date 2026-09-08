import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:frp_gui_client/core/errors/app_exceptions.dart';

void main() {
  group('AppException', () {
    test('toString 只输出文案，不出现 Instance of', () {
      const e = ConnectionException('frpc 启动失败');
      expect(e.toString(), 'frpc 启动失败');
    });

    test('四个子类都可携带 tip 和 cause', () {
      const cause = '原始错误';
      const e = StorageException('保存配置失败', tip: '请检查磁盘空间', cause: cause);

      expect(e.message, '保存配置失败');
      expect(e.tip, '请检查磁盘空间');
      expect(e.cause, cause);
      expect(e, isA<AppException>());
    });
  });

  group('errorMessage 用户文案转换', () {
    test('AppException 无 tip 时只显示文案', () {
      expect(errorMessage(const ConfigException('配置不存在')), '配置不存在');
    });

    test('AppException 带 tip 时追加括号建议', () {
      expect(
        errorMessage(const ConnectionException('FRP 已在运行中', tip: '请先断开当前连接')),
        'FRP 已在运行中（请先断开当前连接）',
      );
    });

    test('FormatException 显示格式错误与原因', () {
      const e = FormatException('Unexpected character');
      expect(errorMessage(e), '文件格式不正确: Unexpected character');
    });

    test('PathNotFoundException 显示文件不存在', () {
      const e = PathNotFoundException('C:\\x.toml', OSError());
      expect(errorMessage(e), '文件或目录不存在');
    });

    test('FileSystemException 显示读写失败', () {
      const e = FileSystemException();
      expect(errorMessage(e), '文件读写失败');
    });

    test('未知异常不暴露原始内容', () {
      expect(errorMessage(Exception('secret internal detail')),
          '发生未知错误，详情请查看日志');
      expect(errorMessage('raw string error'), '发生未知错误，详情请查看日志');
    });
  });
}
