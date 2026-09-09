// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// 主题模式枚举
enum AppThemeMode {
  light, // 浅色
  dark, // 深色
  auto, // 自动（根据时间）
}

/// 主题模式 Provider
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>(
  (ref) => ThemeModeNotifier(),
);

/// 应用主题模式 Provider（用于设置页面）
final appThemeModeProvider =
    StateNotifierProvider<AppThemeModeNotifier, AppThemeMode>(
      (ref) => AppThemeModeNotifier(ref),
    );

/// 主题模式状态管理
class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.system);

  void setThemeMode(ThemeMode mode) {
    state = mode;
  }
}

/// 应用主题模式状态管理
class AppThemeModeNotifier extends StateNotifier<AppThemeMode> {
  final Ref _ref;
  static const String _boxName = 'settings';
  static const String _themeKey = 'theme_mode';

  AppThemeModeNotifier(this._ref) : super(AppThemeMode.auto) {
    _loadThemeMode();
  }

  /// 加载主题模式
  Future<void> _loadThemeMode() async {
    try {
      final box = await Hive.openBox(_boxName);
      final savedMode = box.get(_themeKey, defaultValue: 'auto') as String;

      switch (savedMode) {
        case 'light':
          state = AppThemeMode.light;
          _updateThemeMode(ThemeMode.light);
          break;
        case 'dark':
          state = AppThemeMode.dark;
          _updateThemeMode(ThemeMode.dark);
          break;
        case 'auto':
        default:
          state = AppThemeMode.auto;
          _updateAutoTheme();
          break;
      }
    } catch (e) {
      debugPrint('加载主题模式失败: $e');
      state = AppThemeMode.auto;
      _updateAutoTheme();
    }
  }

  /// 设置主题模式
  Future<void> setThemeMode(AppThemeMode mode) async {
    state = mode;

    try {
      final box = await Hive.openBox(_boxName);
      await box.put(_themeKey, mode.name);
    } catch (e) {
      debugPrint('保存主题模式失败: $e');
    }

    switch (mode) {
      case AppThemeMode.light:
        _updateThemeMode(ThemeMode.light);
        break;
      case AppThemeMode.dark:
        _updateThemeMode(ThemeMode.dark);
        break;
      case AppThemeMode.auto:
        _updateAutoTheme();
        break;
    }
  }

  /// 更新主题模式
  void _updateThemeMode(ThemeMode mode) {
    _ref.read(themeModeProvider.notifier).setThemeMode(mode);
  }

  /// 根据时间自动更新主题
  void _updateAutoTheme() {
    final now = DateTime.now();
    final hour = now.hour;

    // 北京时间日出日落时间（简化版本）
    // 夏季：6:00-19:00 浅色，其他时间深色
    // 冬季：7:00-17:00 浅色，其他时间深色
    // 这里使用简化的规则：6:00-18:00 浅色
    final isDaytime = hour >= 6 && hour < 18;

    _updateThemeMode(isDaytime ? ThemeMode.light : ThemeMode.dark);
  }

  /// 检查并更新自动主题（用于定时刷新）
  void checkAutoTheme() {
    if (state == AppThemeMode.auto) {
      _updateAutoTheme();
    }
  }
}
