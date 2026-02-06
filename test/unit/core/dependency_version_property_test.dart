import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

// Feature: project-scaffold, Property 2: Dependency Version Constraints
// Validates: Requirements 3.9
void main() {
  group('Dependency Version Constraint Property Tests', () {
    test(
      'Property 2: All dependencies should have version constraints',
      () {
        final pubspecFile = File('pubspec.yaml');
        expect(
          pubspecFile.existsSync(),
          true,
          reason: 'pubspec.yaml must exist',
        );

        final content = pubspecFile.readAsStringSync();
        final yaml = loadYaml(content) as Map;

        final violations = <String>[];

        // Check dependencies
        if (yaml.containsKey('dependencies')) {
          final dependencies = yaml['dependencies'] as Map;
          dependencies.forEach((key, value) {
            // Skip SDK dependencies
            if (value is Map && value.containsKey('sdk')) {
              return;
            }

            // Check if version is specified
            if (value == null || value == 'any') {
              violations.add('Dependency "$key" has no version constraint');
            } else if (value is String) {
              // Version should not be 'any' or empty
              if (value.trim().isEmpty || value.trim() == 'any') {
                violations.add(
                  'Dependency "$key" has invalid version: "$value"',
                );
              }
            } else if (value is Map) {
              // For path/git dependencies, check if version is specified
              if (!value.containsKey('version') &&
                  !value.containsKey('path') &&
                  !value.containsKey('git')) {
                violations.add('Dependency "$key" has no version constraint');
              }
            }
          });
        }

        // Check dev_dependencies
        if (yaml.containsKey('dev_dependencies')) {
          final devDependencies = yaml['dev_dependencies'] as Map;
          devDependencies.forEach((key, value) {
            // Skip SDK dependencies
            if (value is Map && value.containsKey('sdk')) {
              return;
            }

            // Check if version is specified
            if (value == null || value == 'any') {
              violations.add('Dev dependency "$key" has no version constraint');
            } else if (value is String) {
              // Version should not be 'any' or empty
              if (value.trim().isEmpty || value.trim() == 'any') {
                violations.add(
                  'Dev dependency "$key" has invalid version: "$value"',
                );
              }
            } else if (value is Map) {
              // For path/git dependencies, check if version is specified
              if (!value.containsKey('version') &&
                  !value.containsKey('path') &&
                  !value.containsKey('git')) {
                violations.add(
                  'Dev dependency "$key" has no version constraint',
                );
              }
            }
          });
        }

        expect(
          violations,
          isEmpty,
          reason:
              'Found version constraint violations:\n${violations.join('\n')}',
        );
      },
      tags: ['property-test'],
    );

    test(
      'Property 2: Version constraints should use proper format',
      () {
        final pubspecFile = File('pubspec.yaml');
        final content = pubspecFile.readAsStringSync();
        final yaml = loadYaml(content) as Map;

        final violations = <String>[];
        final versionPattern = RegExp(r'^\^?\d+\.\d+\.\d+');

        void checkVersionFormat(String key, dynamic value, String type) {
          if (value is String && !value.startsWith('sdk:')) {
            if (!versionPattern.hasMatch(value)) {
              violations.add(
                '$type "$key" has invalid version format: "$value"',
              );
            }
          }
        }

        // Check dependencies
        if (yaml.containsKey('dependencies')) {
          final dependencies = yaml['dependencies'] as Map;
          dependencies.forEach((key, value) {
            if (value is! Map || !value.containsKey('sdk')) {
              checkVersionFormat(key, value, 'Dependency');
            }
          });
        }

        // Check dev_dependencies
        if (yaml.containsKey('dev_dependencies')) {
          final devDependencies = yaml['dev_dependencies'] as Map;
          devDependencies.forEach((key, value) {
            if (value is! Map || !value.containsKey('sdk')) {
              checkVersionFormat(key, value, 'Dev dependency');
            }
          });
        }

        expect(
          violations,
          isEmpty,
          reason: 'Found version format violations:\n${violations.join('\n')}',
        );
      },
      tags: ['property-test'],
    );
  });
}
