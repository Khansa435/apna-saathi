import 'dart:math';

import '../../../core/constants/pillar.dart';
import 'diary_entry.dart';
import 'yaad_repository.dart';

/// The write-side data contract Learn and Do depend on (build order §2.9:
/// Remember is fed by entries the other pillars already write). Features
/// call one short method and never touch DiaryEntry/ids/timestamps.
///
/// [now] and [random] are injectable for deterministic tests.
class DiaryLogger {
  DiaryLogger(
    this._repo, {
    DateTime Function()? now,
    Random? random,
  })  : _now = now ?? DateTime.now,
        _random = random ?? Random();

  final YaadRepository _repo;
  final DateTime Function() _now;
  final Random _random;

  String _newId(DateTime ts) =>
      '${ts.microsecondsSinceEpoch}-${_random.nextInt(1 << 20)}';

  Future<DiaryEntry> _write({
    required DiaryKind kind,
    required Pillar pillar,
    required String topic,
    String? details,
    String? localeCode,
  }) async {
    final ts = _now();
    final entry = DiaryEntry(
      id: _newId(ts),
      timestamp: ts,
      pillar: pillar,
      kind: kind,
      topic: topic.trim(),
      details: details?.trim(),
      localeAtCreation: localeCode,
    );
    await _repo.log(entry);
    return entry;
  }

  // --- Learn ---

  /// Tell Me About… / Sing the Lesson — "Learnt about {topic}" (§2.4.3).
  Future<DiaryEntry> logLearned(String topic, {String? localeCode}) =>
      _write(
        kind: DiaryKind.learned,
        pillar: Pillar.learn,
        topic: topic,
        localeCode: localeCode,
      );

  /// Open-ended mic question — "Asked about {topic}".
  Future<DiaryEntry> logAsked(String topic, {String? localeCode}) => _write(
        kind: DiaryKind.asked,
        pillar: Pillar.learn,
        topic: topic,
        localeCode: localeCode,
      );

  // --- Do ---

  /// What to Wear — "Wore the {garment}"; [band] kept as a recall detail
  /// (e.g. "cool") (§2.5.1).
  Future<DiaryEntry> logWore(
    String garment, {
    String? band,
    String? localeCode,
  }) =>
      _write(
        kind: DiaryKind.wore,
        pillar: Pillar.doIt,
        topic: garment,
        details: band,
        localeCode: localeCode,
      );

  /// Cook with Me — "Cooked {recipe}" on completion (§2.5.2).
  Future<DiaryEntry> logCooked(String recipe, {String? localeCode}) =>
      _write(
        kind: DiaryKind.cooked,
        pillar: Pillar.doIt,
        topic: recipe,
        localeCode: localeCode,
      );

  /// Is This OK? — "Checked {thing}"; [verdict] (fresh/spoiled/…) kept as
  /// a recall detail (§2.5.3).
  Future<DiaryEntry> logChecked(
    String thing, {
    String? verdict,
    String? localeCode,
  }) =>
      _write(
        kind: DiaryKind.checked,
        pillar: Pillar.doIt,
        topic: thing,
        details: verdict,
        localeCode: localeCode,
      );

  // --- Remember (manual) ---

  /// Voice-added note: "Saathi, write that I sang in assembly today"
  /// (§2.6.1). Stored verbatim.
  Future<DiaryEntry> logManual(String text, {String? localeCode}) => _write(
        kind: DiaryKind.manual,
        pillar: Pillar.remember,
        topic: text,
        localeCode: localeCode,
      );
}
