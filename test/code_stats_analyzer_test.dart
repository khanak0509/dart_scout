import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'package:dart_scout/src/analyzer/code_stats_analyzer.dart';

void main() {
  group('CodeStatsAnalyzer', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('dart_scout_stats');
      Directory(p.join(tempDir.path, 'lib')).createSync(recursive: true);
      File(p.join(tempDir.path, 'lib', 'a.dart')).writeAsStringSync('''
// comment

void main() {
  // do
  print('hello');
}
''');
      File(p.join(tempDir.path, 'lib', 'b.dart')).writeAsStringSync('''
int add(int a, int b) {
  return a + b;
}
''');
    });

    tearDown(() {
      tempDir.deleteSync(recursive: true);
    });

    test('counts files, lines, blanks, comments', () async {
      final analyzer = CodeStatsAnalyzer(projectPath: tempDir.path);
      final res = await analyzer.run();
      expect(res.totalFiles, 2);
      expect(res.totalDirs, greaterThanOrEqualTo(1));
      expect(res.totalLines, 9);
      expect(res.blankLines, 1); // one blank between comment and code
      expect(res.commentLines, 2);
      expect(res.codeLines, res.totalLines - res.blankLines - res.commentLines);
      expect(res.largestFileLines, greaterThan(0));
      expect(res.largestFilePath.isNotEmpty, isTrue);
      expect(res.mostRecentFilePath.isNotEmpty, isTrue);
    });
  });
}
