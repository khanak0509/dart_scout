import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'package:dart_scout/src/analyzer/import_analyzer.dart';

void main() {
  group('ImportAnalyzer', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('dart_scout_imports');
      final libDir = Directory(p.join(tempDir.path, 'lib'))
        ..createSync(recursive: true);
      File(p.join(libDir.path, 'one.dart')).writeAsStringSync('''
import 'dart:math';
import 'package:path/path.dart' as path;

void foo() {
  print('hi');
}
''');
      File(p.join(libDir.path, 'two.dart')).writeAsStringSync('''
import 'dart:convert';

String bar(String input) => input.toUpperCase();
''');
    });

    tearDown(() {
      tempDir.deleteSync(recursive: true);
    });

    test('detects unused imports', () async {
      final analyzer = ImportAnalyzer(projectPath: tempDir.path);
      final res = await analyzer.run();
      expect(res.totalFiles, 2);
      expect(res.filesWithUnused.length, 3);
      expect(res.filesWithUnused.any((u) => u.import.contains('dart:math')),
          isTrue);
      expect(res.filesWithUnused.any((u) => u.import.contains('package:path')),
          isTrue);
      expect(res.filesWithUnused.any((u) => u.import.contains('dart:convert')),
          isTrue);
    });
  });
}
