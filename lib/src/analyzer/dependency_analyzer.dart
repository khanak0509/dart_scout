import 'dart:async';
import 'dart:io';

import '../models/dependency_result.dart';
import '../utils/pubspec_parser.dart';
import '../utils/pub_api_client.dart';

class DependencyAnalyzer {
  final String projectPath;
  final PubApiClient client;

  DependencyAnalyzer({required this.projectPath, PubApiClient? client})
      : client = client ?? PubApiClient();

  Future<DependencyResult> run() async {
    final parser = PubspecParser(projectPath);
    final pub = await parser.parsePubspec();
    final lock = await parser.parseLock();

    final total = pub.dependencies.length;
    final outdated = <OutdatedPackage>[];
    final deprecated = <DeprecatedPackage>[];

    for (final entry in pub.dependencies.entries) {
      final name = entry.key;
      final resolved = lock[name];
      try {
        final info = await client.fetchPackage(name);
        if (info == null) continue; // path/git or not found
        if (info.discontinued) {
          deprecated.add(
              DeprecatedPackage(name: name, current: resolved ?? 'unknown'));
        }
        if (resolved != null && _isVersionNewer(info.latestVersion, resolved)) {
          outdated.add(OutdatedPackage(
              name: name, current: resolved, latest: info.latestVersion));
        }
      } catch (e) {
        stderr.writeln('Warning: failed to check $name: $e');
      }
      // small delay to respect rate limits
      await Future.delayed(const Duration(milliseconds: 100));
    }

    return DependencyResult(
        total: total, outdated: outdated, deprecated: deprecated);
  }

  bool _isVersionNewer(String latest, String current) {
    try {
      final lParts = latest
          .split(RegExp(r'[^0-9]+'))
          .where((s) => s.isNotEmpty)
          .map(int.parse)
          .toList();
      final cParts = current
          .split(RegExp(r'[^0-9]+'))
          .where((s) => s.isNotEmpty)
          .map(int.parse)
          .toList();
      final n = [lParts.length, cParts.length].reduce((a, b) => a > b ? a : b);
      for (var i = 0; i < n; i++) {
        final lp = i < lParts.length ? lParts[i] : 0;
        final cp = i < cParts.length ? cParts[i] : 0;
        if (lp > cp) return true;
        if (lp < cp) return false;
      }
    } catch (_) {}
    return false;
  }
}
