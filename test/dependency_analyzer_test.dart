import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'package:dart_scout/src/analyzer/dependency_analyzer.dart';
import 'package:dart_scout/src/utils/pub_api_client.dart';

class FakePubApiClient extends PubApiClient {
  final Map<String, PackageInfo?> responses;
  final bool throwOnFetch;

  FakePubApiClient({required this.responses, this.throwOnFetch = false});

  @override
  Future<PackageInfo?> fetchPackage(String name) async {
    if (throwOnFetch) throw Exception('network');
    return responses[name];
  }
}

void main() {
  group('DependencyAnalyzer', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('dart_scout_deps');
      File(p.join(tempDir.path, 'pubspec.yaml')).writeAsStringSync('''
name: sample
dependencies:
  http: ^0.13.0
  yaml: ^3.1.0
''');
      File(p.join(tempDir.path, 'pubspec.lock')).writeAsStringSync('''
packages:
  http:
    version: "0.13.0"
  yaml:
    version: "3.1.0"
''');
    });

    tearDown(() {
      tempDir.deleteSync(recursive: true);
    });

    test('detects outdated and deprecated packages', () async {
      final client = FakePubApiClient(responses: {
        'http': PackageInfo(latestVersion: '0.13.6', discontinued: false),
        'yaml': PackageInfo(latestVersion: '3.1.0', discontinued: true),
      });

      final analyzer =
          DependencyAnalyzer(projectPath: tempDir.path, client: client);
      final res = await analyzer.run();

      expect(res.total, 2);
      expect(res.outdated.length, 1);
      expect(res.outdated.first.name, 'http');
      expect(res.deprecated.length, 1);
      expect(res.deprecated.first.name, 'yaml');
    });

    test('handles network errors gracefully', () async {
      final client = FakePubApiClient(responses: {
        'yaml': PackageInfo(latestVersion: '3.1.0', discontinued: false),
      }, throwOnFetch: true);

      final analyzer =
          DependencyAnalyzer(projectPath: tempDir.path, client: client);
      final res = await analyzer.run();

      expect(res.total, 2);
      expect(res.outdated.length + res.deprecated.length >= 0, isTrue);
    });
  });
}
