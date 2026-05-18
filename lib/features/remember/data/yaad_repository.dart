import 'diary_entry.dart';

/// The single seam between Yaad and its storage. Learn/Do write through
/// [log]; the Yaad screen reads day views; the cross-pillar badge uses
/// [lastInteractionWith]; the voice query uses [answerQuery].
///
/// Structured reads (day views, topic lookup) are exact and need no model.
/// [answerQuery] is semantic and is fulfilled by the flutter_gemma RAG
/// adapter once the model is wired (Technical Brief §8) — it lives behind
/// this same interface so nothing else changes when it lands.
abstract interface class YaadRepository {
  /// Append one entry. Called by every Learn/Do action and manual add.
  Future<void> log(DiaryEntry entry);

  /// All entries for a calendar day, newest first. Backs Today + Past days.
  Future<List<DiaryEntry>> entriesForDay(DateTime day);

  /// Days that have at least one entry, newest first — drives the swipe /
  /// date picker in Past days (brief §2.6.1).
  Future<List<DateTime>> daysWithEntries();

  /// Most recent prior entry about [topic], or null. Powers the
  /// cross-pillar "You saw this before — last Thursday" badge (§2.6.1).
  /// Structured/exact match only; semantic linking is [answerQuery]'s job.
  Future<DiaryEntry?> lastInteractionWith(
    String topic, {
    int lookbackDays = 90,
  });

  /// Open voice query: "have I eaten injeer before?", "when did I last
  /// cook biryani?". Returns one short sentence, or null if not yet
  /// available (semantic layer pending). Never throws on "not found" —
  /// no failure states (brief §1.4).
  Future<String?> answerQuery(String question);
}
