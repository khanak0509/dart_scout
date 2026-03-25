import 'dart:convert';
import 'dart:io';
import '../../dart_scout.dart' show HealthReport;

/// Writes the health report as pretty JSON to stdout.
class JsonReporter {
  Future<void> report(HealthReport report) async {
    final encoder = const JsonEncoder.withIndent('  ');
    final out = encoder.convert(report.toJson());
    // Write to stdout
    stdoutWrite('$out\n');
  }

  void stdoutWrite(String s) => stdout.write(s);
}
