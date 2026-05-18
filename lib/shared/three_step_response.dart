/// The default answer shape across Saathi (Project Brief §2.3). Wherever
/// Saathi answers an open question — Tell Me About, What to Wear, Is This
/// OK?, future features — the reply is exactly three steps. Gemma's native
/// function calling produces this structure; the UI never invents it.
library;

/// One step: a short step-name ("subtitle") and 1–2 short sentences.
class StepCard {
  const StepCard({required this.subtitle, required this.body});

  final String subtitle;
  final String body;

  /// Spoken form for TTS — Saathi reads the step name then the body
  /// (voice plays in parallel with the visual reveal, §2.3).
  String get speech => '$subtitle. $body';

  factory StepCard.fromJson(Map<String, dynamic> json) => StepCard(
        subtitle: json['subtitle'] as String,
        body: json['body'] as String,
      );

  Map<String, dynamic> toJson() => {'subtitle': subtitle, 'body': body};
}

/// Exactly three steps. The count is the app's visual signature, so it is
/// enforced, not assumed.
class ThreeStepResponse {
  ThreeStepResponse(this.steps)
      : assert(steps.length == 3, 'A 3-step response must have 3 steps');

  final List<StepCard> steps;

  factory ThreeStepResponse.of(StepCard one, StepCard two, StepCard three) =>
      ThreeStepResponse([one, two, three]);

  factory ThreeStepResponse.fromJson(Map<String, dynamic> json) =>
      ThreeStepResponse(
        (json['steps'] as List)
            .map((e) => StepCard.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() =>
      {'steps': steps.map((s) => s.toJson()).toList()};

  /// Everything spoken, in order — used by "Say it again".
  String get fullSpeech => steps.map((s) => s.speech).join(' ');
}
