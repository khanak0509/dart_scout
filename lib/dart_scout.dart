library dart_scout;

export 'src/analyzer/dependency_analyzer.dart';
export 'src/analyzer/format_analyzer.dart';
export 'src/analyzer/import_analyzer.dart';
export 'src/analyzer/code_stats_analyzer.dart';
export 'src/analyzer/security_analyzer.dart';

export 'src/models/health_report.dart';
export 'src/models/dependency_result.dart';
export 'src/models/import_result.dart';
export 'src/models/format_result.dart';
export 'src/models/stats_result.dart';
export 'src/models/security_result.dart';

export 'src/output/terminal_reporter.dart';
export 'src/output/json_reporter.dart';

export 'src/utils/pubspec_parser.dart';
export 'src/utils/file_walker.dart';
export 'src/utils/pub_api_client.dart';

export 'src/runner.dart';

const String packageVersion = '1.0.0';
