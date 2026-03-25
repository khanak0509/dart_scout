import 'dart:async';

import 'package:path/path.dart' as p;

import '../models/import_result.dart';
import '../utils/file_walker.dart';

class ImportAnalyzer {
  final String projectPath;

  ImportAnalyzer({required this.projectPath});

  Future<ImportResult> run() async {
    final files = <String>[];
    final unused = <UnusedImport>[];

    await for (final file in walkDartFiles(projectPath)) {
      final rel = p.relative(file.path, from: projectPath);
      files.add(rel);
      try {
        final content = await file.readAsString();
        final lines = content.split('\n');
        final importLines = <String>[];
        final importRegex = RegExp('^\\s*import\\s+["\']([^"\']+)["\']');
        for (final line in lines) {
          final match = importRegex.firstMatch(line);
          if (match != null) importLines.add(line.trim());
        }

        final body =
            lines.where((l) => !l.trim().startsWith('import')).join('\n');

        for (final imp in importLines) {
          final aliasMatch = RegExp('as\\s+(\\w+)').firstMatch(imp);
          final imported =
              RegExp('["\']([^"\']+)["\']').firstMatch(imp)?.group(1) ?? '';

          // Skip relative imports to reduce false positives; they are usually local symbols used implicitly.
          if (imported.startsWith('.') || imported.startsWith('..')) {
            continue;
          }

          final tokens = <String>{};
          if (aliasMatch != null) {
            tokens.add(aliasMatch.group(1)!);
          }
          if (imported.isNotEmpty) {
            final base = p.basename(imported).replaceAll('.dart', '');
            if (base.isNotEmpty) tokens.add(base);
            final parts = base.split('_').where((p) => p.isNotEmpty).toList();
            if (parts.isNotEmpty) {
              final camel = parts.first +
                  parts
                      .skip(1)
                      .map((p) => p[0].toUpperCase() + p.substring(1))
                      .join();
              final pascal =
                  parts.map((p) => p[0].toUpperCase() + p.substring(1)).join();
              tokens.add(camel);
              tokens.add(pascal);
            }
            if (imported.contains('/')) {
              tokens.add(imported.split('/').first.replaceAll('package:', ''));
            }
            if (imported.startsWith('dart:')) {
              tokens.addAll(_knownDartSymbols(imported));
            }
          }

          final used = tokens.any(
            (t) =>
                t.isNotEmpty &&
                RegExp('\\b${RegExp.escape(t)}\\b').hasMatch(body),
          );
          if (!used) {
            unused.add(UnusedImport(file: rel, import: imp));
          }
        }
      } catch (_) {
        // ignore unreadable files
      }
    }

    return ImportResult(totalFiles: files.length, filesWithUnused: unused);
  }

  Iterable<String> _knownDartSymbols(String uri) {
    final lib = uri.replaceFirst('dart:', '');
    switch (lib) {
      case 'io':
        return const {
          'File',
          'Directory',
          'stdout',
          'stderr',
          'stdin',
          'Process',
          'HttpClient'
        };
      case 'async':
        return const {'Future', 'Stream', 'Completer', 'Timer'};
      case 'convert':
        return const {
          'json',
          'utf8',
          'base64',
          'LineSplitter',
          'jsonEncode',
          'jsonDecode',
          'JsonEncoder',
          'JsonDecoder'
        };
      case 'math':
        return const {'Random', 'pi', 'max', 'min', 'sin', 'cos'};
      case 'collection':
        return const {'Queue', 'HashMap', 'LinkedHashMap'};
      default:
        return const {};
    }
  }
}
