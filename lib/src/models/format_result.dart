import 'dart:convert';

class FormatResult {
  final bool isClean;
  final List<String> files;
  final int formattedCount;

  const FormatResult(
      {required this.isClean, required this.files, this.formattedCount = 0});

  Map<String, dynamic> toJson() => {
        'isClean': isClean,
        'files': files,
        'formattedCount': formattedCount,
      };

  FormatResult copyWith(
          {bool? isClean, List<String>? files, int? formattedCount}) =>
      FormatResult(
        isClean: isClean ?? this.isClean,
        files: files ?? this.files,
        formattedCount: formattedCount ?? this.formattedCount,
      );

  @override
  String toString() => jsonEncode(toJson());
}
