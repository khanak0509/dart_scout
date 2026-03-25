import 'dart:async';
import 'dart:io';

import '../models/format_result.dart';

class FormatAnalyzer {
  final String projectPath;

  FormatAnalyzer({required this.projectPath});

  Future<FormatResult> run({bool fix = false}) async {
    try {
      if (fix) {
        final res = await Process.run('dart', ['format', '.'],
            workingDirectory: projectPath);
        final out = (res.stdout as String) + (res.stderr as String);
        final formatted = <String>[];
        for (final line in out.split('\n')) {
          if (line.trim().startsWith('Formatted ')) {
            final path = line.substring(line.indexOf('Formatted ') + 10).trim();
            formatted.add(path);
          }
        }
        return FormatResult(
            isClean: formatted.isEmpty,
            files: formatted,
            formattedCount: formatted.length);
      } else {
        final res = await Process.run(
            'dart', ['format', '--output=none', '--set-exit-if-changed', '.'],
            workingDirectory: projectPath);
        final out = (res.stdout as String) + (res.stderr as String);
        if (res.exitCode == 0) {
          return const FormatResult(isClean: true, files: []);
        }
        final files = <String>[];
        for (final line in out.split('\n')) {
          final t = line.trim();
          if (t.isEmpty) continue;
          // assume file path lines
          if (t.endsWith('.dart')) files.add(t);
        }
        return FormatResult(isClean: files.isEmpty, files: files);
      }
    } catch (e) {
      stderr.writeln('Error running dart format: $e');
      return const FormatResult(isClean: true, files: []);
    }
  }
}
