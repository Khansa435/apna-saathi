import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// TTS lifecycle for UI feedback. [speakingText] lets a specific speaker
/// icon (step card / question bubble) show an active state.
enum TtsState { idle, speaking }

/// Process-lifetime singleton wrapping `flutter_tts` (matches the
/// Gemma / ASR / Camera service pattern).
///
/// Strict-graceful: if the requested language has no on-device voice the
/// call is a silent no-op (logged), never a crash. English is normally
/// available offline on Android; Urdu is device-dependent.
class TtsService extends ChangeNotifier {
  TtsService._();
  static final TtsService instance = TtsService._();

  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;

  TtsState _state = TtsState.idle;
  TtsState get state => _state;
  bool get isSpeaking => _state == TtsState.speaking;

  String? _speakingText;
  String? get speakingText => _speakingText;

  // Bumped by every public speak(). A running speakSequence() captures
  // its own value and bails the moment this changes — so a user tapping
  // a replay icon (or a new ask) cleanly aborts the auto-read instead of
  // fighting it.
  int _seqGen = 0;

  static const searchingCueEn = 'Looking for an answer';
  static const searchingCueUr = 'جواب تلاش کر رہا ہوں';

  void _set(TtsState s, {String? text}) {
    _state = s;
    _speakingText = s == TtsState.speaking ? text : null;
    notifyListeners();
  }

  Future<void> _ensureInit() async {
    if (_initialized) return;
    _initialized = true;
    await _tts.awaitSpeakCompletion(true);
    await _tts.setSpeechRate(0.45); // a touch slower — accessibility
    _tts.setCompletionHandler(() => _set(TtsState.idle));
    _tts.setCancelHandler(() => _set(TtsState.idle));
    _tts.setErrorHandler((msg) {
      debugPrint('[TtsService] error: $msg');
      _set(TtsState.idle);
    });
  }

  bool _truthy(dynamic v) => v == true || v == 1 || v == '1';

  /// Speak [text]. Cuts over any current utterance and interrupts any
  /// running [speakSequence]. Picks an on-device voice for the locale;
  /// silent no-op (logged) if none is available.
  Future<void> speak(String text, {required bool isUrdu}) {
    _seqGen++; // a manual speak supersedes any in-flight sequence
    return _speakInternal(text, isUrdu: isUrdu);
  }

  /// Speak the "Looking for an answer" cue in the active language.
  Future<void> speakSearchingCue({required bool isUrdu}) =>
      speak(isUrdu ? searchingCueUr : searchingCueEn, isUrdu: isUrdu);

  /// Read [texts] sequentially, each after the previous finishes. Bails
  /// cleanly if superseded (user tapped a replay icon, or a new ask
  /// started) — does not fight the user.
  Future<void> speakSequence(
    List<String> texts, {
    required bool isUrdu,
  }) async {
    final myGen = ++_seqGen;
    for (final t in texts) {
      if (_seqGen != myGen) return; // superseded — stop the auto-read
      await _speakInternal(t, isUrdu: isUrdu);
    }
  }

  Future<void> _speakInternal(String text, {required bool isUrdu}) async {
    if (text.trim().isEmpty) return;
    try {
      await _ensureInit();
      await _tts.stop(); // cut over whatever is speaking
      _set(TtsState.idle);

      final candidates =
          isUrdu ? const ['ur-PK', 'ur-IN', 'ur'] : const ['en-US', 'en'];
      String? chosen;
      for (final lang in candidates) {
        if (_truthy(await _tts.isLanguageAvailable(lang))) {
          chosen = lang;
          break;
        }
      }
      if (chosen == null) {
        debugPrint('[TtsService] no on-device voice for '
            '${isUrdu ? "Urdu" : "English"} — silent no-op');
        return;
      }

      await _tts.setLanguage(chosen);
      _set(TtsState.speaking, text: text);
      debugPrint('[TtsService] speaking ($chosen)');
      await _tts.speak(text); // resolves on completion (awaitSpeakCompletion)
      if (identical(_speakingText, text) || _speakingText == text) {
        _set(TtsState.idle);
      }
    } catch (e) {
      debugPrint('[TtsService] speak failed: $e');
      _set(TtsState.idle);
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (e) {
      debugPrint('[TtsService] stop ignored: $e');
    }
    _set(TtsState.idle);
  }
}
