import 'dart:convert';

class StatsResult {
  final int totalFiles;
  final int totalLines;
  final int blankLines;
  final int commentLines;
  final int codeLines;
  final int totalDirs;
  final String largestFilePath;
  final int largestFileLines;
  final String mostRecentFilePath;
  final DateTime? mostRecentModified;

  const StatsResult({
    required this.totalFiles,
    required this.totalLines,
    required this.blankLines,
    required this.commentLines,
    required this.codeLines,
    required this.totalDirs,
    required this.largestFilePath,
    required this.largestFileLines,
    required this.mostRecentFilePath,
    required this.mostRecentModified,
  });

  const StatsResult.empty()
      : totalFiles = 0,
        totalLines = 0,
        blankLines = 0,
        commentLines = 0,
        codeLines = 0,
        totalDirs = 0,
        largestFilePath = '',
        largestFileLines = 0,
        mostRecentFilePath = '',
        mostRecentModified = null;

  Map<String, dynamic> toJson() => {
        'totalFiles': totalFiles,
        'totalLines': totalLines,
        'blankLines': blankLines,
        'commentLines': commentLines,
        'codeLines': codeLines,
        'totalDirs': totalDirs,
        'largestFilePath': largestFilePath,
        'largestFileLines': largestFileLines,
        'mostRecentFilePath': mostRecentFilePath,
        'mostRecentModified': mostRecentModified?.toIso8601String(),
      };

  StatsResult copyWith({
    int? totalFiles,
    int? totalLines,
    int? blankLines,
    int? commentLines,
    int? codeLines,
    int? totalDirs,
    String? largestFilePath,
    int? largestFileLines,
    String? mostRecentFilePath,
    DateTime? mostRecentModified,
  }) =>
      StatsResult(
        totalFiles: totalFiles ?? this.totalFiles,
        totalLines: totalLines ?? this.totalLines,
        blankLines: blankLines ?? this.blankLines,
        commentLines: commentLines ?? this.commentLines,
        codeLines: codeLines ?? this.codeLines,
        totalDirs: totalDirs ?? this.totalDirs,
        largestFilePath: largestFilePath ?? this.largestFilePath,
        largestFileLines: largestFileLines ?? this.largestFileLines,
        mostRecentFilePath: mostRecentFilePath ?? this.mostRecentFilePath,
        mostRecentModified: mostRecentModified ?? this.mostRecentModified,
      );

  @override
  String toString() => jsonEncode(toJson());
}
