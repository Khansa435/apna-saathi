import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../shared/three_step_response.dart';
import '../../learn/tell_me_about/gemma_service.dart';
import '../../learn/tell_me_about/models/tma_item.dart';
import '../../learn/tell_me_about/tts_service.dart';

/// Do → "Do it with Me". Same chat history as Tell Me About, but the
/// answer is 3 ORDERED steps the user ticks off one at a time (Option A:
/// guided sequential flow). Reuses GemmaService / TtsService / the shared
/// TmaItem model unchanged.
///
/// This pass: a captured photo is shown as context but NOT sent to Gemma
/// (Do uses the text-only ordered prompt; vision is a Tell Me About
/// feature only). The mic transcript is the task.
class TaskHelperController extends ChangeNotifier {
  TaskHelperController({GemmaService? gemma})
      : _gemma = gemma ?? GemmaService.instance;

  final GemmaService _gemma;

  final List<TmaItem> _items = <TmaItem>[];
  List<TmaItem> get items => List.unmodifiable(_items);

  bool _thinking = false;
  bool get isThinking => _thinking;

  // Progress for the most recent answer. currentStep is 1..3 while
  // working, 4 once all three are done. A new ask() resets both.
  int _currentStep = 1;
  int get currentStep => _currentStep;
  final Set<int> _completedSteps = <int>{};
  Set<int> get completedSteps => Set.unmodifiable(_completedSteps);

  /// Testing/debug default — real task comes from the mic transcript.
  static const placeholderTaskEn = 'How do I make tea?';

  // Encouragement is English-only this pass (Urdu deferred); spoken with
  // isUrdu:false so TTS picks the English voice even in Urdu mode.
  static const _afterStep1 = 'Great! Now the next step.';
  static const _afterStep2 = "You're almost done!";
  static const _afterStep3 = 'Well done! You finished it!';

  void addPhoto(String path) {
    _items.add(PhotoItem(path));
    notifyListeners();
  }

  /// Tell path: [task] is the ASR transcript. question bubble → thinking
  /// → 3 ordered steps. Reads the task back + "Looking for an answer"
  /// before Gemma, then auto-reads step 1. On failure shows the fallback.
  Future<void> ask({required String task, required bool isUrdu}) async {
    if (_thinking) return;

    _items.add(QuestionItem(task));
    _items.add(const ThinkingItem());
    _thinking = true;
    _currentStep = 1;
    _completedSteps.clear();
    notifyListeners();

    if (task.trim().isNotEmpty) {
      await TtsService.instance.speak(task, isUrdu: isUrdu);
    }
    await TtsService.instance.speakSearchingCue(isUrdu: isUrdu);

    ThreeStepResponse answer;
    try {
      answer = await _gemma.generateThreeOrderedSteps(task, isUrdu: isUrdu);
    } catch (_) {
      answer = _gemma.fallbackResponse(isUrdu);
    }

    _items.removeWhere((it) => it is ThinkingItem);
    _items.add(AnswerItem(answer));
    _thinking = false;
    _currentStep = 1;
    _completedSteps.clear();
    notifyListeners();

    // Auto-read step 1 only (the rest unlock as the user ticks).
    if (answer.steps.isNotEmpty) {
      unawaited(
        TtsService.instance.speak(answer.steps.first.body, isUrdu: isUrdu),
      );
    }
  }

  /// Tick the checkbox of step [stepNumber] (1-based). Ignored unless it
  /// is the currently-active step (out-of-order taps do nothing —
  /// locked-in Option A). Plays the encouragement cue, unlocks + auto-
  /// reads the next step, or finishes on step 3.
  void tickStep(int stepNumber, {required bool isUrdu}) {
    if (_thinking || stepNumber != _currentStep) return;

    _completedSteps.add(stepNumber);

    final AnswerItem? answer = _latestAnswer();
    final steps = answer?.response.steps;

    if (stepNumber >= 3) {
      _currentStep = 4; // all done
      notifyListeners();
      unawaited(TtsService.instance.speak(_afterStep3, isUrdu: false));
      return;
    }

    // Encouragement, then advance + auto-read the newly active step.
    final cue = stepNumber == 1 ? _afterStep1 : _afterStep2;
    _currentStep = stepNumber + 1;
    notifyListeners();

    unawaited(() async {
      await TtsService.instance.speak(cue, isUrdu: false);
      if (steps != null && _currentStep <= steps.length) {
        await TtsService.instance
            .speak(steps[_currentStep - 1].body, isUrdu: isUrdu);
      }
    }());
  }

  AnswerItem? _latestAnswer() {
    for (var i = _items.length - 1; i >= 0; i--) {
      final it = _items[i];
      if (it is AnswerItem) return it;
    }
    return null;
  }
}
