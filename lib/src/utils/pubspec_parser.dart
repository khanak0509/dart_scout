import 'dart:io';

import 'package:yaml/yaml.dart';

class PubspecData {
  final String name;
  final String? description;
  final String? version;
  final Map<String, String> dependencies;
  final Map<String, String> devDependencies;
  final String? sdkConstraint;

  PubspecData(
      {required this.name,
      this.description,
      this.version,
      required this.dependencies,
      required this.devDependencies,
      this.sdkConstraint});
}

class PubspecParser {
  final String projectPath;

  PubspecParser(this.projectPath);

  Future<PubspecData> parsePubspec() async {
    final file = File('$projectPath/pubspec.yaml');
    if (!file.existsSync()) {
      throw FileSystemException('pubspec.yaml not found', projectPath);
    }
    final content = await file.readAsString();
    final doc = loadYaml(content);
    final name = doc['name']?.toString() ?? 'unknown';
    final description = doc['description']?.toString();
    final version = doc['version']?.toString();
    final sdkConstraint = doc['environment']?['sdk']?.toString();

    Map<String, String> deps = {};
    final rawDeps = doc['dependencies'];
    if (rawDeps is YamlMap) {
      for (final k in rawDeps.keys) {
        final v = rawDeps[k];
        deps[k.toString()] = v is String ? v : v?.toString() ?? 'any';
      }
    }

    Map<String, String> devDeps = {};
    final rawDev = doc['dev_dependencies'];
    if (rawDev is YamlMap) {
      for (final k in rawDev.keys) {
        final v = rawDev[k];
        devDeps[k.toString()] = v is String ? v : v?.toString() ?? 'any';
      }
    }

    return PubspecData(
      name: name,
      description: description,
      version: version,
      dependencies: deps,
      devDependencies: devDeps,
      sdkConstraint: sdkConstraint,
    );
  }

  /// Parse pubspec.lock to return a map of packageName -> resolvedVersion
  Future<Map<String, String>> parseLock() async {
    final file = File('$projectPath/pubspec.lock');
    if (!file.existsSync()) return {};
    final content = await file.readAsString();
    final doc = loadYaml(content);
    final packages = <String, String>{};
    final pkgs = doc['packages'];
    if (pkgs is YamlMap) {
      for (final k in pkgs.keys) {
        final entry = pkgs[k];
        if (entry is YamlMap) {
          final version = entry['version']?.toString();
          if (version != null) packages[k.toString()] = version;
        }
      }
    }
    return packages;
  }
}
