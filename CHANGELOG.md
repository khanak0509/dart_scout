# Changelog

All notable changes to this project will be documented in this file.

The format is based on "Keep a Changelog" and this project adheres to Semantic Versioning.

## [1.0.0] - 2026-03-25
### Added
- Initial release of `dart_scout` — a CLI tool that analyzes Dart and Flutter projects and prints a health report.
- Dependency analysis against pub.dev
- Format check and auto-fix via `dart format`
- Unused import detection
- Code statistics (lines, files, dirs, largest file)
- Simple security scanner using a curated list of vulnerable package versions
- JSON and terminal (colored) reporters
- Unit tests for core analyzers and utils
