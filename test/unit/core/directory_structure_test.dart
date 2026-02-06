import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Directory Structure Tests', () {
    test('should have all required core directories', () {
      expect(Directory('lib/core/constants').existsSync(), true);
      expect(Directory('lib/core/theme').existsSync(), true);
      expect(Directory('lib/core/router').existsSync(), true);
      expect(Directory('lib/core/di').existsSync(), true);
    });

    test('should have all required presentation directories', () {
      expect(Directory('lib/presentation/screens').existsSync(), true);
      expect(Directory('lib/presentation/widgets').existsSync(), true);
      expect(Directory('lib/presentation/providers').existsSync(), true);
    });

    test('should have all required presentation screen directories', () {
      expect(Directory('lib/presentation/screens/home').existsSync(), true);
      expect(
        Directory('lib/presentation/screens/configuration').existsSync(),
        true,
      );
      expect(Directory('lib/presentation/screens/logs').existsSync(), true);
      expect(Directory('lib/presentation/screens/settings').existsSync(), true);
    });

    test('should have all required presentation widget directories', () {
      expect(Directory('lib/presentation/widgets/common').existsSync(), true);
      expect(
        Directory('lib/presentation/widgets/navigation').existsSync(),
        true,
      );
      expect(Directory('lib/presentation/widgets/cards').existsSync(), true);
    });

    test('should have all required domain directories', () {
      expect(Directory('lib/domain/entities').existsSync(), true);
      expect(Directory('lib/domain/usecases').existsSync(), true);
      expect(Directory('lib/domain/repositories').existsSync(), true);
    });

    test('should have all required data directories', () {
      expect(Directory('lib/data/models').existsSync(), true);
      expect(Directory('lib/data/repositories').existsSync(), true);
      expect(Directory('lib/data/datasources').existsSync(), true);
    });

    test('should have all required data datasource directories', () {
      expect(Directory('lib/data/datasources/local').existsSync(), true);
      expect(Directory('lib/data/datasources/process').existsSync(), true);
    });

    test('directory names should follow snake_case convention', () {
      final directories = [
        'lib/core/constants',
        'lib/core/theme',
        'lib/core/router',
        'lib/core/di',
        'lib/presentation/screens',
        'lib/presentation/widgets',
        'lib/presentation/providers',
        'lib/domain/entities',
        'lib/domain/usecases',
        'lib/domain/repositories',
        'lib/data/models',
        'lib/data/repositories',
        'lib/data/datasources',
      ];

      final snakeCasePattern = RegExp(r'^[a-z_/]+$');

      for (final dir in directories) {
        final dirName = dir.split('/').last;
        expect(
          snakeCasePattern.hasMatch(dirName),
          true,
          reason: 'Directory "$dirName" should follow snake_case convention',
        );
      }
    });
  });
}
