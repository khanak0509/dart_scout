import 'dart:convert';

class VulnerablePackage {
  final String name;
  final String version;
  final String description;
  final String severity; // LOW/MEDIUM/HIGH

  const VulnerablePackage(
      {required this.name,
      required this.version,
      required this.description,
      required this.severity});

  Map<String, dynamic> toJson() => {
        'name': name,
        'version': version,
        'description': description,
        'severity': severity
      };

  VulnerablePackage copyWith(
          {String? name,
          String? version,
          String? description,
          String? severity}) =>
      VulnerablePackage(
        name: name ?? this.name,
        version: version ?? this.version,
        description: description ?? this.description,
        severity: severity ?? this.severity,
      );

  @override
  String toString() => jsonEncode(toJson());
}

class SecurityResult {
  final int totalPackages;
  final List<VulnerablePackage> vulnerable;

  const SecurityResult({required this.totalPackages, required this.vulnerable});

  const SecurityResult.empty()
      : totalPackages = 0,
        vulnerable = const [];

  Map<String, dynamic> toJson() => {
        'totalPackages': totalPackages,
        'vulnerable': vulnerable.map((e) => e.toJson()).toList(),
      };

  SecurityResult copyWith(
          {int? totalPackages, List<VulnerablePackage>? vulnerable}) =>
      SecurityResult(
        totalPackages: totalPackages ?? this.totalPackages,
        vulnerable: vulnerable ?? this.vulnerable,
      );

  @override
  String toString() => jsonEncode(toJson());
}
