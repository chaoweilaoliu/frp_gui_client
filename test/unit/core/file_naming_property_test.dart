import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

// Feature: project-scaffold, Property 1: File Naming Convention Compliance
// Validates: Requirements 2.5
void main() {
  group('File Naming Convention Property Tests', () {
    test(
      'Property 1: All Dart files and directories should follow snake_case',
      () {
        final snakeCasePattern = RegExp(r'^[a-z][a-z0-9_]*\.dart$');
        final dirSnakeCasePattern = RegExp(r'^[a-z][a-z0-9_]*$');

        final libDir = Directory('lib');
        final violations = <String>[];

        if (libDir.existsSync()) {
          libDir.listSync(recursive: true).forEach((entity) {
            if (entity is File && entity.path.endsWith('.dart')) {
              final fileName = entity.path.split(Platform.pathSeparator).last;
              if (!snakeCasePattern.hasMatch(fileName)) {
                violations.add('File: ${entity.path}');
              }
            } else if (entity is Directory) {
              final dirName = entity.path.split(Platform.pathSeparator).last;
              // Skip hidden directories and special directories
              if (!dirName.startsWith('.') &&
                  dirName != 'lib' &&
                  !dirSnakeCasePattern.hasMatch(dirName)) {
                violations.add('Directory: ${entity.path}');
              }
            }
          });
        }

        expect(
          violations,
          isEmpty,
          reason:
              'Found naming convention violations:\n${violations.join('\n')}',
        );
      },
      tags: ['property-test'],
    );

    test(
      'Property 1: Test files should also follow snake_case convention',
      () {
        final snakeCasePattern = RegExp(r'^[a-z][a-z0-9_]*_test\.dart$');

        final testDir = Directory('test');
        final violations = <String>[];

        if (testDir.existsSync()) {
          testDir.listSync(recursive: true).forEach((entity) {
            if (entity is File && entity.path.endsWith('.dart')) {
              final fileName = entity.path.split(Platform.pathSeparator).last;
              if (!snakeCasePattern.hasMatch(fileName)) {
                violations.add('Test file: ${entity.path}');
              }
            }
          });
        }

        expect(
          violations,
          isEmpty,
          reason:
              'Found test file naming violations:\n${violations.join('\n')}',
        );
      },
      tags: ['property-test'],
    );
  });
}
