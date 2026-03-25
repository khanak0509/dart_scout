import 'dart:convert';

class OutdatedPackage {
  final String name;
  final String current;
  final String latest;

  const OutdatedPackage(
      {required this.name, required this.current, required this.latest});

  Map<String, dynamic> toJson() =>
      {'name': name, 'current': current, 'latest': latest};

  OutdatedPackage copyWith({String? name, String? current, String? latest}) =>
      OutdatedPackage(
        name: name ?? this.name,
        current: current ?? this.current,
        latest: latest ?? this.latest,
      );

  @override
  String toString() => jsonEncode(toJson());
}

class DeprecatedPackage {
  final String name;
  final String current;

  const DeprecatedPackage({required this.name, required this.current});

  Map<String, dynamic> toJson() => {'name': name, 'current': current};

  DeprecatedPackage copyWith({String? name, String? current}) =>
      DeprecatedPackage(
        name: name ?? this.name,
        current: current ?? this.current,
      );

  @override
  String toString() => jsonEncode(toJson());
}

class DependencyResult {
  final int total;
  final List<OutdatedPackage> outdated;
  final List<DeprecatedPackage> deprecated;

  const DependencyResult(
      {required this.total, required this.outdated, required this.deprecated});

  const DependencyResult.empty()
      : total = 0,
        outdated = const [],
        deprecated = const [];

  Map<String, dynamic> toJson() => {
        'total': total,
        'outdated': outdated.map((e) => e.toJson()).toList(),
        'deprecated': deprecated.map((e) => e.toJson()).toList(),
      };

  DependencyResult copyWith(
          {int? total,
          List<OutdatedPackage>? outdated,
          List<DeprecatedPackage>? deprecated}) =>
      DependencyResult(
        total: total ?? this.total,
        outdated: outdated ?? this.outdated,
        deprecated: deprecated ?? this.deprecated,
      );

  @override
  String toString() => jsonEncode(toJson());
}
