import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frp_gui_client/domain/entities/app_settings.dart';
import 'package:frp_gui_client/domain/repositories/settings_repository.dart';
import 'package:frp_gui_client/presentation/providers/settings_provider.dart';

/// 可控的设置仓储假实现
class FakeSettingsRepository implements SettingsRepository {
  AppSettings stored;
  final List<AppSettings> saveCalls = [];
  Object? saveError;

  FakeSettingsRepository([AppSettings? initial]) : stored = initial ?? const AppSettings();

  @override
  Future<AppSettings> getSettings() async => stored;

  @override
  Future<void> saveSettings(AppSettings settings) async {
    if (saveError != null) throw saveError!;
    saveCalls.add(settings);
    stored = settings;
  }
}

/// 等待 notifier 完成异步加载与持久化
Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 50));

void main() {
  test('初始加载后应提供已保存的设置', () async {
    final repo = FakeSettingsRepository(
      const AppSettings(autoReconnect: true, minimizeToTray: true),
    );
    final container = ProviderContainer(
      overrides: [settingsRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);

    final notifier = container.read(settingsProvider.notifier);
    await settle();

    // 注意：加载时会以系统注册表为准同步 launchAtStartup（测试环境恒为 false）
    final settings = notifier.state.value;
    expect(settings, isNotNull);
    expect(settings!.autoReconnect, isTrue);
    expect(settings.minimizeToTray, isTrue);
    expect(settings.launchAtStartup, isFalse);
  });

  test('更新单项设置应更新状态并持久化', () async {
    final repo = FakeSettingsRepository();
    final container = ProviderContainer(
      overrides: [settingsRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);

    final notifier = container.read(settingsProvider.notifier);
    await settle();

    await notifier.setMinimizeToTray(true);
    await settle();

    expect(notifier.state.value?.minimizeToTray, isTrue);
    expect(repo.stored.minimizeToTray, isTrue);

    await notifier.setAutoReconnect(true);
    await settle();

    expect(notifier.state.value?.autoReconnect, isTrue);
    expect(repo.stored.autoReconnect, isTrue);
    expect(repo.stored.minimizeToTray, isTrue, reason: '其他设置项不应被覆盖');
  });

  test('持久化失败时应回滚状态', () async {
    final repo = FakeSettingsRepository();
    repo.saveError = Exception('disk full');
    final container = ProviderContainer(
      overrides: [settingsRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);

    final notifier = container.read(settingsProvider.notifier);
    await settle();

    await notifier.setAutoReconnect(true);
    await settle();

    expect(notifier.state.value?.autoReconnect, isFalse, reason: '保存失败应回滚为原值');
  });
}
