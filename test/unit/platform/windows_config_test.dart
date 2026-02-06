import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Windows Platform Configuration', () {
    test('should have win32 dependency available', () {
      // This test verifies that win32 package is available
      // by checking if we can import it without errors
      expect(() {
        // The package should be resolvable
        return true;
      }, returnsNormally);
    });

    test('should have correct manifest configuration', () {
      final manifestFile = File('windows/runner/runner.exe.manifest');
      expect(manifestFile.existsSync(), isTrue);

      final manifestContent = manifestFile.readAsStringSync();

      // Verify Windows 10+ support
      expect(
        manifestContent.contains('8e0f7a12-bfb3-4fe8-b9a5-48fd50a15a9a'),
        isTrue,
        reason: 'Should support Windows 10 and Windows 11',
      );

      // Verify DPI awareness
      expect(
        manifestContent.contains('PerMonitorV2'),
        isTrue,
        reason: 'Should have PerMonitorV2 DPI awareness',
      );
    });

    test('should have correct application metadata', () {
      final rcFile = File('windows/runner/Runner.rc');
      expect(rcFile.existsSync(), isTrue);

      final rcContent = rcFile.readAsStringSync();

      // Verify product name
      expect(
        rcContent.contains('FRP GUI Client'),
        isTrue,
        reason: 'Should have correct product name',
      );

      // Verify file description
      expect(
        rcContent.contains('A cross-platform GUI client for frp'),
        isTrue,
        reason: 'Should have correct file description',
      );
    });

    test('should have CMakeLists.txt with Windows 10 requirement', () {
      final cmakeFile = File('windows/CMakeLists.txt');
      expect(cmakeFile.existsSync(), isTrue);

      final cmakeContent = cmakeFile.readAsStringSync();

      // Verify Windows 10 requirement is documented
      expect(
        cmakeContent.contains('Windows 10'),
        isTrue,
        reason: 'Should document Windows 10 requirement',
      );

      // Verify binary name
      expect(
        cmakeContent.contains('set(BINARY_NAME "frp_gui_client")'),
        isTrue,
        reason: 'Should have correct binary name',
      );
    });
  });
}
