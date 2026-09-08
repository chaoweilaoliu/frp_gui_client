import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:frp_gui_client/data/repositories/settings_repository_impl.dart';
import 'package:frp_gui_client/domain/entities/app_settings.dart';
import 'package:hive/hive.dart';

void main() {
  late SettingsRepositoryImpl repository;
  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('frp_settings_test');
    Hive.init(tempDir.path);
    repository = SettingsRepositoryImpl();
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  test('未保存时应返回默认设置', () async {
    final settings = await repository.getSettings();

    expect(settings, AppSettings.defaultSettings);
    expect(settings.autoReconnect, isFalse);
    expect(settings.launchAtStartup, isFalse);
    expect(settings.minimizeToTray, isFalse);
  });

  test('保存后应能读回相同设置', () async {
    const settings = AppSettings(
      autoReconnect: true,
      launchAtStartup: true,
      minimizeToTray: true,
    );

    await repository.saveSettings(settings);
    final loaded = await repository.getSettings();

    expect(loaded, settings);
  });

  test('再次保存应覆盖旧设置', () async {
    await repository.saveSettings(
      const AppSettings(autoReconnect: true),
    );
    await repository.saveSettings(
      const AppSettings(autoReconnect: false, minimizeToTray: true),
    );

    final loaded = await repository.getSettings();

    expect(loaded.autoReconnect, isFalse);
    expect(loaded.minimizeToTray, isTrue);
    expect(loaded.launchAtStartup, isFalse);
  });

  test('数据损坏时应回退默认设置', () async {
    final box = await Hive.openBox<String>('settings');
    await box.put('app_settings', 'not a valid json {');
    await box.close();

    final settings = await repository.getSettings();

    expect(settings, AppSettings.defaultSettings);
  });
}
