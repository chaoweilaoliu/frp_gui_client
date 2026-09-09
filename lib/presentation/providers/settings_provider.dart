// FRP GUI Client - 开源 FRP 图形客户端（https://github.com/chaoweilaoliu/frp_gui_client）
// 采用 Apache License 2.0 发布；再分发或修改须保留本声明，详见仓库 LICENSE

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frp_gui_client/core/utils/app_logger.dart';
import 'package:frp_gui_client/core/utils/autostart_manager.dart';
import 'package:frp_gui_client/data/repositories/settings_repository_impl.dart';
import 'package:frp_gui_client/domain/entities/app_settings.dart';
import 'package:frp_gui_client/domain/repositories/settings_repository.dart';

/// 应用设置仓储 Provider
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepositoryImpl();
});

/// 应用设置 Provider
final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AsyncValue<AppSettings>>((ref) {
      return SettingsNotifier(ref.watch(settingsRepositoryProvider));
    });

/// 应用设置状态管理
class SettingsNotifier extends StateNotifier<AsyncValue<AppSettings>> {
  final SettingsRepository _repository;

  SettingsNotifier(this._repository) : super(const AsyncValue.loading()) {
    _load();
  }

  /// 加载已保存的设置，并以注册表状态为准同步开机自启开关
  Future<void> _load() async {
    try {
      var settings = await _repository.getSettings();
      final autostartEnabled = await AutostartManager.isEnabled();
      if (autostartEnabled != settings.launchAtStartup) {
        settings = settings.copyWith(launchAtStartup: autostartEnabled);
        await _repository.saveSettings(settings);
      }
      state = AsyncValue.data(settings);
    } catch (e, stack) {
      AppLogger.error('加载设置失败', e, stack);
      state = const AsyncValue.data(AppSettings.defaultSettings);
    }
  }

  /// 更新自动重连
  Future<void> setAutoReconnect(bool value) =>
      _update(state.value?.copyWith(autoReconnect: value));

  /// 更新开机自启（同时写入系统注册表，失败时回滚）
  Future<void> setLaunchAtStartup(bool value) =>
      _update(state.value?.copyWith(launchAtStartup: value));

  /// 更新最小化到托盘
  Future<void> setMinimizeToTray(bool value) =>
      _update(state.value?.copyWith(minimizeToTray: value));

  Future<void> _update(AppSettings? next) async {
    final old = state.value;
    if (next == null || old == null || next == old) return;

    state = AsyncValue.data(next);

    try {
      await _repository.saveSettings(next);
    } catch (e) {
      AppLogger.error('保存设置失败', e);
      state = AsyncValue.data(old);
      return;
    }

    // 开机自启需要同步系统注册表，失败时回滚状态
    if (next.launchAtStartup != old.launchAtStartup) {
      final ok = next.launchAtStartup
          ? await AutostartManager.enable()
          : await AutostartManager.disable();
      if (!ok) {
        AppLogger.warn('开机自启系统设置失败，已回滚开关状态');
        state = AsyncValue.data(old);
        await _repository.saveSettings(old);
      }
    }
  }
}
