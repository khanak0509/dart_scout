import 'dart:async';
import 'package:path/path.dart' as p;

import '../models/stats_result.dart';
import '../utils/file_walker.dart';

class CodeStatsAnalyzer {
  final String projectPath;

  CodeStatsAnalyzer({required this.projectPath});

  Future<StatsResult> run() async {
    var totalFiles = 0;
    var totalLines = 0;
    var blankLines = 0;
    var commentLines = 0;
    var totalDirsSet = <String>{};
    String largestFilePath = '';
    var largestFileLines = 0;
    String mostRecentFilePath = '';
    DateTime? mostRecentModified;

    await for (final file in walkDartFiles(projectPath)) {
      totalFiles++;
      final rel = p.relative(file.path, from: projectPath);
      totalDirsSet.add(p.dirname(rel));
      try {
        final lines = await file.readAsLines();
        final fileLines = lines.length;
        totalLines += fileLines;
        for (final l in lines) {
          if (l.trim().isEmpty) blankLines++;
          if (l.trim().startsWith('//')) commentLines++;
        }
        if (fileLines > largestFileLines) {
          largestFileLines = fileLines;
          largestFilePath = rel;
        }
        final stat = await file.stat();
        if (mostRecentModified == null ||
            stat.modified.isAfter(mostRecentModified)) {
          mostRecentModified = stat.modified;
          mostRecentFilePath = rel;
        }
      } catch (_) {}
    }

    final codeLines = totalLines - blankLines - commentLines;
    return StatsResult(
      totalFiles: totalFiles,
      totalLines: totalLines,
      blankLines: blankLines,
      commentLines: commentLines,
      codeLines: codeLines < 0 ? 0 : codeLines,
      totalDirs: totalDirsSet.length,
      largestFilePath: largestFilePath,
      largestFileLines: largestFileLines,
      mostRecentFilePath: mostRecentFilePath,
      mostRecentModified: mostRecentModified,
    );
  }
}
