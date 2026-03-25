import 'dart:io';

import 'package:ansi_styles/ansi_styles.dart';

import '../../dart_scout.dart' show HealthReport;

/// Renders a human-friendly terminal report with optional color.
class TerminalReporter {
  final bool color;
  final bool verbose;

  TerminalReporter({this.color = true, this.verbose = false});

  Future<void> report(HealthReport report) async {
    _printHeader(report);
    _printSections(report);
    _printSummary(report);
  }

  String _styleGreen(String text) => color ? AnsiStyles.green.bold(text) : text;
  String _styleYellow(String text) =>
      color ? AnsiStyles.yellow.bold(text) : text;
  String _styleRed(String text) => color ? AnsiStyles.red.bold(text) : text;

  void _printHeader(HealthReport report) {
    final border = '╔══════════════════════════════════════════════════╗';
    final footer = '╚══════════════════════════════════════════════════╝';
    stdout.writeln(border);
    stdout.writeln('║        dart_scout v1.0.0 — Health Report         ║');
    stdout.writeln(footer);
    stdout.writeln('');
    stdout.writeln('  Project   ${report.projectName}');
    stdout.writeln('  Path      ${report.projectPath}');
    stdout.writeln('  Analyzed  ${report.analyzedAt.toLocal()}');
    stdout.writeln('\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
  }

  void _printSections(HealthReport r) {
    _section(
      'Dependencies',
      r.dependencies.outdated.isEmpty && r.dependencies.deprecated.isEmpty,
      ' ${r.dependencies.total} total · ${r.dependencies.outdated.length} outdated · ${r.dependencies.deprecated.length} deprecated',
      warnings: r.dependencies.outdated.isNotEmpty ||
          r.dependencies.deprecated.isNotEmpty,
    );

    _section(
      'Security',
      r.security.vulnerable.isEmpty,
      r.security.vulnerable.isEmpty
          ? 'No vulnerable packages'
          : '${r.security.vulnerable.length} vulnerable packages found',
      errors: r.security.vulnerable.isNotEmpty,
    );

    _section(
      'Unused Imports',
      r.imports.filesWithUnused.isEmpty,
      r.imports.filesWithUnused.isEmpty
          ? 'No unused imports'
          : '${r.imports.filesWithUnused.length} files with unused imports',
      warnings: r.imports.filesWithUnused.isNotEmpty,
    );

    _section(
      'Dart Format',
      r.format.isClean,
      r.format.isClean
          ? 'All files formatted correctly'
          : '${r.format.files.length} files need format',
      warnings: !r.format.isClean,
    );

    _section(
      'Code Stats',
      true,
      '${r.stats.totalLines} lines · ${r.stats.totalFiles} files · ${r.stats.totalDirs} dirs · largest: ${r.stats.largestFilePath} (${r.stats.largestFileLines})',
    );

    if (verbose) {
      _printVerbose(r);
    }
  }

  void _section(String title, bool ok, String message,
      {bool warnings = false, bool errors = false}) {
    final icon = errors
        ? '❌'
        : warnings
            ? '⚠️'
            : '✅';
    String styled(String t) {
      if (errors) return _styleRed(t);
      if (warnings) return _styleYellow(t);
      return _styleGreen(t);
    }

    stdout.writeln('${styled(icon)}  ${styled(title.padRight(15))} $message');
  }

  void _printVerbose(HealthReport r) {
    stdout.writeln('\nDetails (verbose):');
    if (r.dependencies.outdated.isNotEmpty) {
      stdout.writeln('  Outdated dependencies:');
      for (final o in r.dependencies.outdated) {
        stdout.writeln('    - ${o.name}: ${o.current} -> ${o.latest}');
      }
    }
    if (r.dependencies.deprecated.isNotEmpty) {
      stdout.writeln('  Deprecated dependencies:');
      for (final d in r.dependencies.deprecated) {
        stdout.writeln('    - ${d.name} (${d.current})');
      }
    }
    if (r.imports.filesWithUnused.isNotEmpty) {
      stdout.writeln('  Unused imports:');
      for (final u in r.imports.filesWithUnused) {
        stdout.writeln('    - ${u.file}: ${u.import}');
      }
    }
    if (!r.format.isClean) {
      stdout.writeln('  Unformatted files:');
      for (final f in r.format.files) {
        stdout.writeln('    - $f');
      }
    }
    if (r.security.vulnerable.isNotEmpty) {
      stdout.writeln('  Vulnerable packages:');
      for (final v in r.security.vulnerable) {
        stdout.writeln(
            '    - ${v.name} ${v.version} (${v.severity}): ${v.description}');
      }
    }
  }

  void _printSummary(HealthReport r) {
    stdout.writeln('\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
    stdout.writeln(
        '  Analysis completed in ${r.analysisTime.inMilliseconds / 1000.0}s');
  }
}
