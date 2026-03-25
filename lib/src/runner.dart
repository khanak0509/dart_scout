import 'dart:async';
import 'dart:io';

import 'analyzer/dependency_analyzer.dart';
import 'analyzer/format_analyzer.dart';
import 'analyzer/import_analyzer.dart';
import 'analyzer/code_stats_analyzer.dart';
import 'analyzer/security_analyzer.dart';
import 'models/health_report.dart';
import 'models/dependency_result.dart';
import 'models/format_result.dart';
import 'models/import_result.dart';
import 'models/stats_result.dart';
import 'models/security_result.dart';

/// Lightweight wrapper exception used to surface human-friendly errors.
class ToolException implements Exception {
  final String message;
  ToolException(this.message);
  @override
  String toString() => 'ToolException: $message';
}

/// Orchestrates the individual analyzers and returns a combined health report.
class DartScout {
  final String projectPath;
  final bool json;
  final bool fix;
  final bool color;
  final bool verbose;

  const DartScout({
    required this.projectPath,
    this.json = false,
    this.fix = false,
    this.color = true,
    this.verbose = false,
  });

  /// Execute the requested command (or the full suite for `analyze`).
  Future<HealthReport> run({required String command}) async {
    final started = DateTime.now();

    try {
      DependencyResult dependencies = const DependencyResult.empty();
      FormatResult format = const FormatResult(isClean: true, files: []);
      ImportResult imports =
          const ImportResult(totalFiles: 0, filesWithUnused: []);
      StatsResult stats = const StatsResult.empty();
      SecurityResult security = const SecurityResult.empty();

      // Run analyzers depending on command
      if (command == 'analyze' || command == 'deps') {
        final depAnalyzer = DependencyAnalyzer(projectPath: projectPath);
        dependencies = await _withSpinner(
            'Checking dependencies', () => depAnalyzer.run());
      }

      if (command == 'analyze' || command == 'stats') {
        final statsAnalyzer = CodeStatsAnalyzer(projectPath: projectPath);
        stats = await _withSpinner(
            'Gathering code stats', () => statsAnalyzer.run());
      }

      if (command == 'analyze' || command == 'imports') {
        final importAnalyzer = ImportAnalyzer(projectPath: projectPath);
        imports =
            await _withSpinner('Scanning imports', () => importAnalyzer.run());
      }

      if (command == 'analyze' || command == 'security') {
        final secAnalyzer = SecurityAnalyzer(projectPath: projectPath);
        security =
            await _withSpinner('Checking security', () => secAnalyzer.run());
      }

      if (command == 'analyze' ||
          command == 'deps' ||
          command == 'imports' ||
          command == 'stats') {
        final fmtAnalyzer = FormatAnalyzer(projectPath: projectPath);
        format = await _withSpinner(
            'Checking dart format', () => fmtAnalyzer.run(fix: fix));
      }

      final report = HealthReport(
        projectName: _resolveProjectName(),
        projectPath: projectPath,
        analyzedAt: DateTime.now(),
        dependencies: dependencies,
        format: format,
        imports: imports,
        stats: stats,
        security: security,
        analysisTime: DateTime.now().difference(started),
      );

      return report;
    } on FileSystemException catch (e) {
      throw ToolException('File error: ${e.message}');
    } on Exception catch (e) {
      throw ToolException('Analysis failed: $e');
    }
  }

  /// Wrap a future with a tiny terminal spinner so users see progress.
  Future<T> _withSpinner<T>(String label, Future<T> Function() action) async {
    final spinnerChars = ['|', '/', '-', '\\'];
    var i = 0;
    final timer = Timer.periodic(const Duration(milliseconds: 80), (_) {
      stdout.write('\r$label ${spinnerChars[i % spinnerChars.length]}');
      i++;
    });
    try {
      final res = await action();
      timer.cancel();
      stdout.write('\r');
      return res;
    } catch (e) {
      timer.cancel();
      stdout.write('\r');
      rethrow;
    }
  }

  String _resolveProjectName() {
    // Attempt to parse name from pubspec.yaml
    try {
      final file = File('$projectPath/pubspec.yaml');
      if (!file.existsSync()) return pBasename(projectPath);
      final content = file.readAsStringSync();
      final nameMatch = RegExp(r"name:\s*(\S+)").firstMatch(content);
      if (nameMatch != null) return nameMatch.group(1)!;
    } catch (_) {}
    return pBasename(projectPath);
  }
}

String pBasename(String path) => path.split(RegExp(r'/|\\')).last;
