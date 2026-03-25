import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Minimal package metadata returned from pub.dev.
class PackageInfo {
  final String latestVersion;
  final bool discontinued;

  PackageInfo({required this.latestVersion, required this.discontinued});
}

/// Tiny pub.dev HTTP client with in-memory caching and retries.
/// Only the fields we need (latest version + discontinued flag) are fetched.
class PubApiClient {
  final _cache = <String, PackageInfo>{};

  Future<PackageInfo?> fetchPackage(String name) async {
    if (_cache.containsKey(name)) return _cache[name];
    const maxRetries = 3;
    var attempt = 0;
    while (attempt < maxRetries) {
      attempt++;
      try {
        final resp = await http
            .get(Uri.parse('https://pub.dev/api/packages/$name'))
            .timeout(const Duration(seconds: 5));
        if (resp.statusCode == 200) {
          final data = jsonDecode(resp.body) as Map<String, dynamic>;
          // Attempt to find latest version
          String latest = '';
          if (data.containsKey('latest') &&
              data['latest'] is Map &&
              data['latest']['version'] != null) {
            latest = data['latest']['version'].toString();
          } else if (data.containsKey('versions') &&
              data['versions'] is List &&
              (data['versions'] as List).isNotEmpty) {
            final last = (data['versions'] as List).last;
            if (last is Map && last['version'] != null) {
              latest = last['version'].toString();
            }
          }
          final discontinued = (data['discontinued'] == true) ||
              (data['latest']?['discontinued'] == true);
          final info =
              PackageInfo(latestVersion: latest, discontinued: discontinued);
          _cache[name] = info;
          // rate-limit friendly delay
          await Future.delayed(const Duration(milliseconds: 200));
          return info;
        } else if (resp.statusCode == 404) {
          return null;
        } else {
          // retry on server errors
          await Future.delayed(Duration(milliseconds: 200 * attempt));
        }
      } catch (_) {
        await Future.delayed(Duration(milliseconds: 200 * attempt));
      }
    }
    return null;
  }
}
