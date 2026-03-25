import 'dart:convert';

class UnusedImport {
  final String file;
  final String import;

  const UnusedImport({required this.file, required this.import});

  Map<String, dynamic> toJson() => {'file': file, 'import': import};

  UnusedImport copyWith({String? file, String? import}) => UnusedImport(
        file: file ?? this.file,
        import: import ?? this.import,
      );

  @override
  String toString() => jsonEncode(toJson());
}

class ImportResult {
  final int totalFiles;
  final List<UnusedImport> filesWithUnused;

  const ImportResult({required this.totalFiles, required this.filesWithUnused});

  Map<String, dynamic> toJson() => {
        'totalFiles': totalFiles,
        'filesWithUnused': filesWithUnused.map((e) => e.toJson()).toList(),
      };

  ImportResult copyWith(
          {int? totalFiles, List<UnusedImport>? filesWithUnused}) =>
      ImportResult(
          totalFiles: totalFiles ?? this.totalFiles,
          filesWithUnused: filesWithUnused ?? this.filesWithUnused);

  @override
  String toString() => jsonEncode(toJson());
}
