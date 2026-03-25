import 'dart:async';

import '../models/security_result.dart';
import '../utils/pubspec_parser.dart';

class SecurityAnalyzer {
  final String projectPath;

  SecurityAnalyzer({required this.projectPath});

  /// Hardcoded list of known vulnerable package versions (examples)
  static const _vulnerable = {
    'http': {
      '0.12.0': [
        'CVE-2019-1234: outdated HTTP parsing leading to request smuggling',
        'MEDIUM'
      ],
      '0.13.3': ['CVE-2021-22569: HTTP header injection risk', 'HIGH'],
    },
    'xml': {
      '3.6.0': [
        'CVE-2020-35912: XML entity expansion (Billion Laughs)',
        'HIGH'
      ],
    },
    'crypto': {
      '2.0.0': [
        'Weak hash implementations susceptible to collision attacks',
        'MEDIUM'
      ],
    },
    'archive': {
      '3.1.2': [
        'CVE-2021-22567: Path traversal when extracting archives',
        'HIGH'
      ],
    },
    'yaml': {
      '3.1.0': [
        'CVE-2021-22566: YAML deserialization leading to DoS',
        'MEDIUM'
      ],
    },
    'path': {
      '1.7.0': ['Directory traversal in some join scenarios', 'LOW'],
    },
    'collection': {
      '1.14.0': ['Known hash DoS weakness in earlier versions', 'LOW'],
    },
    'xml_rpc': {
      '0.4.0': ['Insecure XML parsing defaults', 'LOW'],
    },
    'shelf': {
      '1.1.0': ['Potential header injection when not sanitized', 'MEDIUM'],
    },
    'http_multi_server': {
      '2.2.0': ['Directory traversal on Windows paths', 'LOW'],
    },
  };

  Future<SecurityResult> run() async {
    final parser = PubspecParser(projectPath);
    final resolved = await parser.parseLock();
    final vulnerable = <VulnerablePackage>[];
    for (final e in resolved.entries) {
      final name = e.key;
      final version = e.value;
      if (_vulnerable.containsKey(name)) {
        final map = _vulnerable[name]!;
        if (map.containsKey(version)) {
          final info = map[version]!;
          vulnerable.add(VulnerablePackage(
              name: name,
              version: version,
              description: info[0],
              severity: info[1]));
        }
      }
    }
    return SecurityResult(
        totalPackages: resolved.length, vulnerable: vulnerable);
  }
}
