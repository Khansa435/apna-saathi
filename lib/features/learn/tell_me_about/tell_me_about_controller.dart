import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../../shared/three_step_response.dart';
import 'gemma_service.dart';
import 'models/tma_item.dart';
import 'tts_service.dart';

/// Holds the Tell Me About chat history. "Show" appends a placeholder
/// photo. "Tell" asks Gemma a question and appends a real 3-step answer.
///
/// The question is still a placeholder constant — voice ASR (Tell records
/// audio → transcribes → that text becomes the question) is a later pass.
/// `ask` already takes the question via the placeholder, so wiring the
/// mic only means passing the transcript instead of the constant.
class TellMeAboutController extends ChangeNotifier {
  TellMeAboutController({GemmaService? gemma})
      : _gemma = gemma ?? GemmaService.instance;

  final GemmaService _gemma;

  final List<TmaItem> _items = <TmaItem>[];
  List<TmaItem> get items => List.unmodifiable(_items);

  bool _thinking = false;
  bool get isThinking => _thinking;

  /// Camera path (stub): append a photo bubble. History is never cleared —
  /// new media appends below previous content (spec behaviour rule).
  void addPhoto(String path) {
    _items.add(PhotoItem(path));
    notifyListeners();
  }

  /// Kept only as a testing/debug fallback default now that the real
  /// question comes from the mic transcript via [ask].
  static const placeholderQuestionEn = 'What is a fig?';
  static const placeholderQuestionUr = 'انجیر کیا ہے؟';

  /// Tell path: [question] is the ASR transcript. question bubble →
  /// thinking bubble → real Gemma 3-step answer. If a photo was taken in
  /// this turn it is sent with the question (vision); otherwise text-only.
  /// On any failure a localized fallback answer is shown instead.
  Future<void> ask({required String question, required bool isUrdu}) async {
    if (_thinking) return;

    // Pair rule: a PhotoItem appearing after the most recent prior
    // QuestionItem means a photo was taken in THIS turn → vision.
    final photoPath = _pendingPhotoPath();

    _items.add(QuestionItem(question));
    _items.add(const ThinkingItem());
    _thinking = true;
    notifyListeners();

    // Read the question back (so the user confirms ASR heard them) then
    // the "Looking for an answer" cue, IN ORDER, before Gemma starts.
    // speak() is non-throwing and returns immediately when no on-device
    // voice exists, so awaiting these never blocks Gemma.
    if (question.trim().isNotEmpty) {
      await TtsService.instance.speak(question, isUrdu: isUrdu);
    }
    await TtsService.instance.speakSearchingCue(isUrdu: isUrdu);

    ThreeStepResponse answer;
    try {
      if (photoPath != null) {
        final bytes = await File(photoPath).readAsBytes();
        answer = await _gemma.generateThreeStepsWithImage(
          question,
          bytes,
          isUrdu: isUrdu,
        );
      } else {
        answer = await _gemma.generateThreeSteps(question, isUrdu: isUrdu);
      }
    } catch (_) {
      // Defensive double-guard: the service already self-handles, but the
      // UI must never be left on a stuck thinking bubble (also covers a
      // missing/unreadable photo file).
      answer = _gemma.fallbackResponse(isUrdu);
    }

    _items.removeWhere((it) => it is ThinkingItem);
    _items.add(AnswerItem(answer));
    _thinking = false;
    notifyListeners();

    // Auto-read the 3 sentences sequentially. Fire-and-forget — the
    // answer is already on screen and tappable for replay; speakSequence
    // bails on its own if the user taps a speaker mid-read.
    unawaited(
      TtsService.instance.speakSequence(
        answer.steps.map((s) => s.body).toList(),
        isUrdu: isUrdu,
      ),
    );
  }

  /// Path of the most recent [PhotoItem] that appears after the most
  /// recent prior [QuestionItem] (i.e. captured in this turn). Null if
  /// there is no such photo.
  String? _pendingPhotoPath() {
    var lastQuestion = -1;
    for (var i = 0; i < _items.length; i++) {
      if (_items[i] is QuestionItem) lastQuestion = i;
    }
    for (var i = _items.length - 1; i > lastQuestion; i--) {
      final it = _items[i];
      if (it is PhotoItem) return it.path;
    }
    return null;
  }
}
