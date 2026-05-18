import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'diary_entry.dart';
import 'yaad_repository.dart';

/// File-backed structured store: one JSON array per calendar day under
/// `<appDocs>/yaad/`. Mirrors the recipe-vault pattern (Technical Brief
/// §10) and keeps us within "no external vector DB" (§16) — this is plain
/// entry persistence, not a vector index.
///
/// The flutter_gemma RAG store is a SEPARATE concern: when wired, a RAG
/// adapter wraps this (writing each entry as a RAG document on [log]) and
/// overrides [answerQuery] with real semantic recall. Structured reads stay
/// here because they're exact and need no model.
///
/// [rootDir] is injectable so this is unit-testable with a temp dir, no
/// platform plugin needed (same pattern as ClimateRepository).
class FileYaadRepository implements YaadRepository {
  FileYaadRepository(this.rootDir);

  final Directory rootDir;

  static Future<FileYaadRepository> create() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/yaad');
    if (!await dir.exists()) await dir.create(recursive: true);
    return FileYaadRepository(dir);
  }

  String _dayKey(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}';
  }

  File _fileForDay(DateTime day) =>
      File('${rootDir.path}/${_dayKey(day)}.json');

  Future<List<DiaryEntry>> _readFile(File f) async {
    if (!await f.exists()) return [];
    try {
      final list = jsonDecode(await f.readAsString()) as List;
      return list
          .map((e) => DiaryEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    } on FormatException {
      // A corrupt day file must never crash Yaad — degrade to empty.
      return [];
    }
  }

  @override
  Future<void> log(DiaryEntry entry) async {
    if (!await rootDir.exists()) await rootDir.create(recursive: true);
    final f = _fileForDay(entry.timestamp);
    final entries = await _readFile(f)..add(entry);
    await f.writeAsString(
      jsonEncode(entries.map((e) => e.toJson()).toList()),
      flush: true,
    );
  }

  @override
  Future<List<DiaryEntry>> entriesForDay(DateTime day) async {
    final entries = await _readFile(_fileForDay(day));
    entries.sort((a, b) => b.timestamp.compareTo(a.timestamp)); // newest 1st
    return entries;
  }

  @override
  Future<List<DateTime>> daysWithEntries() async {
    if (!await rootDir.exists()) return [];
    final days = <DateTime>[];
    await for (final e in rootDir.list()) {
      if (e is! File || !e.path.endsWith('.json')) continue;
      final name = e.uri.pathSegments.last.replaceAll('.json', '');
      final parts = name.split('-');
      if (parts.length != 3) continue;
      final y = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      final d = int.tryParse(parts[2]);
      if (y == null || m == null || d == null) continue;
      days.add(DateTime(y, m, d));
    }
    days.sort((a, b) => b.compareTo(a)); // newest first
    return days;
  }

  @override
  Future<DiaryEntry?> lastInteractionWith(
    String topic, {
    int lookbackDays = 90,
  }) async {
    final needle = topic.trim().toLowerCase();
    if (needle.isEmpty) return null;

    final days = await daysWithEntries();
    final cutoff = DateTime.now().subtract(Duration(days: lookbackDays));
    for (final day in days) {
      if (day.isBefore(cutoff)) break; // days are newest-first
      final entries = await entriesForDay(day); // already newest-first
      for (final e in entries) {
        final hay = e.topic.toLowerCase();
        if (hay.contains(needle) || needle.contains(hay)) return e;
      }
    }
    return null;
  }

  @override
  Future<String?> answerQuery(String question) async {
    // Semantic recall needs embeddings → fulfilled by the flutter_gemma
    // RAG adapter that wraps this repository. Returning null (not throwing)
    // keeps the no-failure-states rule until that lands (brief §1.4).
    return null;
  }
}
