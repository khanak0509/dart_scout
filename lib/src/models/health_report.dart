import 'dart:convert';

import 'dependency_result.dart';
import 'format_result.dart';
import 'import_result.dart';
import 'stats_result.dart';
import 'security_result.dart';

class HealthReport {
  final String projectName;
  final String projectPath;
  final DateTime analyzedAt;
  final DependencyResult dependencies;
  final FormatResult format;
  final ImportResult imports;
  final StatsResult stats;
  final SecurityResult security;
  final Duration analysisTime;

  const HealthReport({
    required this.projectName,
    required this.projectPath,
    required this.analyzedAt,
    required this.dependencies,
    required this.format,
    required this.imports,
    required this.stats,
    required this.security,
    required this.analysisTime,
  });

  Map<String, dynamic> toJson() => {
        'projectName': projectName,
        'projectPath': projectPath,
        'analyzedAt': analyzedAt.toIso8601String(),
        'dependencies': dependencies.toJson(),
        'format': format.toJson(),
        'imports': imports.toJson(),
        'stats': stats.toJson(),
        'security': security.toJson(),
        'analysisTimeMs': analysisTime.inMilliseconds,
      };

  HealthReport copyWith({
    String? projectName,
    String? projectPath,
    DateTime? analyzedAt,
    DependencyResult? dependencies,
    FormatResult? format,
    ImportResult? imports,
    StatsResult? stats,
    SecurityResult? security,
    Duration? analysisTime,
  }) =>
      HealthReport(
        projectName: projectName ?? this.projectName,
        projectPath: projectPath ?? this.projectPath,
        analyzedAt: analyzedAt ?? this.analyzedAt,
        dependencies: dependencies ?? this.dependencies,
        format: format ?? this.format,
        imports: imports ?? this.imports,
        stats: stats ?? this.stats,
        security: security ?? this.security,
        analysisTime: analysisTime ?? this.analysisTime,
      );

  @override
  String toString() => jsonEncode(toJson());
}
