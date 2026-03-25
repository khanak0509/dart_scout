import 'dart:async';
import 'dart:io';
import 'package:path/path.dart' as p;

Stream<File> walkDartFiles(String root,
    {String extension = '.dart', List<String>? excludeDirs}) async* {
  final dir = Directory(root);
  if (!dir.existsSync()) return;
  final excludes = excludeDirs ??
      ['.dart_tool', 'build', '.pub-cache', '.git', 'node_modules'];
  await for (final ent in dir.list(recursive: true, followLinks: false)) {
    try {
      if (ent is File) {
        final rel = p.relative(ent.path, from: root);
        final parts = p.split(rel);
        if (parts.any((p) => excludes.contains(p))) continue;
        if (p.extension(ent.path) == extension) yield ent;
      }
    } catch (_) {
      // skip files we can't read
    }
  }
}
