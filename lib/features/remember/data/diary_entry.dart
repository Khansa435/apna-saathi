import '../../../core/constants/pillar.dart';

/// The Yaad memory model (Project Brief §2.6, Technical Brief §8). Every
/// Learn/Do action writes one of these. We store STRUCTURED facts (kind +
/// topic), never a baked caption string — captions are rendered in the
/// current UI language at display time, so past entries re-localize when
/// the language toggle flips (brief §2.7). The same entry also serializes
/// to a RAG document so flutter_gemma's on-device store can answer semantic
/// recall ("have I eaten injeer before?") later, behind the repository.

/// What happened. Maps 1:1 to the feature that wrote it and to the caption
/// verb + icon the Yaad screen will render.
enum DiaryKind {
  learned, // Tell Me About / Sing the Lesson  → "Learnt about {topic}"
  wore, //    What to Wear                      → "Wore the {topic}"
  cooked, //  Cook with Me                      → "Cooked {topic}"
  checked, // Is This OK?                       → "Checked {topic}"
  asked, //   open mic question                 → "Asked about {topic}"
  manual, //  voice-added note                  → "{topic}" verbatim
}

class DiaryEntry {
  DiaryEntry({
    required this.id,
    required this.timestamp,
    required this.pillar,
    required this.kind,
    required this.topic,
    this.details,
    this.localeAtCreation,
  });

  /// Stable unique id (timestamp + random suffix; no uuid dep, §18).
  final String id;
  final DateTime timestamp;
  final Pillar pillar;
  final DiaryKind kind;

  /// The thing this entry is about: "fig", "cotton kameez", "daal". For a
  /// manual note this is the free text she dictated.
  final String topic;

  /// Optional extra fact for richer recall: the Is This OK? verdict
  /// ("fresh"), the weather band for What to Wear ("cool"), etc.
  final String? details;

  /// The UI language when written (e.g. 'ur'). Display still follows the
  /// CURRENT locale; this is kept only as RAG metadata / provenance.
  final String? localeAtCreation;

  DateTime get day =>
      DateTime(timestamp.year, timestamp.month, timestamp.day);

  // --- JSON (per-day file persistence, Technical Brief §10) ---

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'pillar': pillar.name,
        'kind': kind.name,
        'topic': topic,
        if (details != null) 'details': details,
        if (localeAtCreation != null) 'localeAtCreation': localeAtCreation,
      };

  factory DiaryEntry.fromJson(Map<String, dynamic> json) => DiaryEntry(
        id: json['id'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        pillar: Pillar.values.byName(json['pillar'] as String),
        kind: DiaryKind.values.byName(json['kind'] as String),
        topic: json['topic'] as String,
        details: json['details'] as String?,
        localeAtCreation: json['localeAtCreation'] as String?,
      );

  // --- RAG document contract (Technical Brief §8) ---
  //
  // The flutter_gemma RAG adapter (added once the model is wired) embeds
  // [ragText] and stores [ragMetadata] alongside it. Defined now so Yaad's
  // voice query and the cross-pillar "you saw this before" badge query a
  // stable shape. Gemma is multilingual, so an English canonical sentence
  // still matches an Urdu spoken query.

  String get ragText {
    final base = switch (kind) {
      DiaryKind.learned => 'Learned about $topic',
      DiaryKind.wore => 'Wore the $topic',
      DiaryKind.cooked => 'Cooked $topic',
      DiaryKind.checked => 'Checked $topic',
      DiaryKind.asked => 'Asked about $topic',
      DiaryKind.manual => topic,
    };
    return details == null ? base : '$base ($details)';
  }

  Map<String, dynamic> get ragMetadata => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'pillar': pillar.name,
        'kind': kind.name,
        'topic': topic,
      };
}
