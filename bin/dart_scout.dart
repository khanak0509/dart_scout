#!/usr/bin/env dart

import 'dart:async';
import 'dart:io';

import 'package:args/args.dart';
import 'package:path/path.dart' as p;

import 'package:dart_scout/dart_scout.dart' as ds;

Future<int> main(List<String> args) async {
  final parser = ArgParser()
    ..addFlag('help', abbr: 'h', negatable: false, help: 'Show this help menu')
    ..addFlag('version', negatable: false, help: 'Print the dart_scout version')
    ..addFlag('json', defaultsTo: false, help: 'Print results as JSON')
    ..addFlag('fix', defaultsTo: false, help: 'Run dart format to auto-fix files')
    ..addFlag('no-color', defaultsTo: false, help: 'Disable colored output')
    ..addFlag('verbose', abbr: 'v', defaultsTo: false, help: 'Show extra details while running')
    ..addOption('path', abbr: 'p', help: 'Project path (defaults to current dir)', defaultsTo: '.');

  final results = parser.parse(args);

  if (results['help'] as bool) {
  stdout.writeln('dart_scout — your friendly Dart/Flutter project health scout');
  stdout.writeln('Usage: dart_scout <command> [options]\n');
  stdout.writeln('Commands: analyze (default), deps, imports, stats, security');
  stdout.writeln('\nOptions:');
  stdout.writeln(parser.usage);
    return 0;
  }

  if (results['version'] as bool) {
    stdout.writeln('dart_scout v${ds.packageVersion}');
    return 0;
  }

  final cmd = results.rest.isEmpty ? 'analyze' : results.rest.first;
  final path = p.normalize(p.absolute(results['path'] as String));
  final json = results['json'] as bool;
  final fix = results['fix'] as bool;
  final noColor = results['no-color'] as bool;
  final verbose = results['verbose'] as bool;

  final runner = ds.DartScout(
    projectPath: path,
    json: json,
    fix: fix,
    color: !noColor,
    verbose: verbose,
  );

  try {
    final report = await runner.run(command: cmd);
    if (json) {
      final reporter = ds.JsonReporter();
      await reporter.report(report);
    } else {
      final reporter = ds.TerminalReporter(
        color: !noColor,
        verbose: verbose,
      );
      await reporter.report(report);
    }

    // exit codes: 0 success, 1 analysis issues found
    final hasIssues = report.dependencies.outdated.isNotEmpty ||
        report.dependencies.deprecated.isNotEmpty ||
        report.imports.filesWithUnused.isNotEmpty ||
        report.security.vulnerable.isNotEmpty ||
        !report.format.isClean;

    final code = hasIssues ? 1 : 0;
    exitCode = code;
    return code;
  } on ds.ToolException catch (e) {
    stderr.writeln('Error: ${e.message}');
    exitCode = 2;
    return 2;
  } catch (e, st) {
    stderr.writeln('Unexpected error: $e');
    stderr.writeln(st);
    exitCode = 2;
    return 2;
  }
}
