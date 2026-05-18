import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// ASR lifecycle for the UI. `unavailable` is sticky once detected (no
/// on-device English engine, or mic permission denied).
enum AsrState { idle, listening, unavailable }

/// Process-lifetime singleton wrapping `speech_to_text`.
///
/// Strict on-device, English only this pass (Urdu voice is deferred — the
/// screen blocks the Urdu path before reaching here). `initialize()` is
/// lazy on first [listen]. The diagnostic check (initialize + list
/// locales) runs inline and decides usability programmatically.
class AsrService extends ChangeNotifier {
  AsrService._();
  static final AsrService instance = AsrService._();

  final SpeechToText _stt = SpeechToText();

  bool _initAttempted = false;
  bool _available = false;
  String? _enLocaleId;

  AsrState _state = AsrState.idle;
  AsrState get state => _state;
  bool get isListening => _state == AsrState.listening;

  String _transcript = '';
  Completer<String?>? _completer;
  Timer? _finalizeTimer;
  DateTime? _listenStartedAt;

  // Min time between starting and an accepted stop, so the tap that
  // starts listening can't immediately stop it (double-fire / debounce).
  static const _startStopLockout = Duration(milliseconds: 500);
  // Grace period after the stop/done event for the recognizer to emit
  // the FINAL result (which carries the last word) before we read it.
  static const _finalizeGrace = Duration(milliseconds: 500);

  void _set(AsrState s) {
    _state = s;
    notifyListeners();
  }

  /// Initialize once and find an on-device English locale. Returns true
  /// only if strict on-device English ASR is usable. Never throws.
  Future<bool> _ensureInit() async {
    if (_initAttempted) return _available;
    _initAttempted = true;
    try {
      final ok = await _stt.initialize(
        onError: (e) => debugPrint('[AsrService] error: ${e.errorMsg}'),
        onStatus: _onStatus,
      );
      if (!ok) {
        _available = false;
        _set(AsrState.unavailable);
        return false;
      }
      // Pick an English locale id (Android reports e.g. en_US / en-US).
      LocaleName? en;
      for (final l in await _stt.locales()) {
        final id = l.localeId.toLowerCase().replaceAll('-', '_');
        if (id == 'en_us') {
          en = l;
          break;
        }
        en ??= id.startsWith('en') ? l : null;
      }
      _enLocaleId = en?.localeId;
      _available = _enLocaleId != null;
      _set(_available ? AsrState.idle : AsrState.unavailable);
      debugPrint('[AsrService] available=$_available locale=$_enLocaleId');
      return _available;
    } catch (e) {
      debugPrint('[AsrService] init exception: $e');
      _available = false;
      _set(AsrState.unavailable);
      return false;
    }
  }

  /// Start a listen session (max 30 s, strict on-device, English).
  /// Resolves with the trimmed transcript, or null if unavailable /
  /// permission denied / nothing heard. Completes when the session ends
  /// (timeout, [stopAndFinish], or a final result).
  Future<String?> listen() async {
    if (_state == AsrState.listening) return null;
    if (!await _ensureInit()) return null;
    if (!await _stt.hasPermission) {
      _set(AsrState.unavailable);
      return null;
    }

    _transcript = '';
    _finalizeTimer?.cancel();
    _finalizeTimer = null;
    final completer = Completer<String?>();
    _completer = completer;
    _listenStartedAt = DateTime.now();
    _set(AsrState.listening);
    debugPrint('[AsrService] listening started (locale=$_enLocaleId)');
    try {
      await _stt.listen(
        onResult: _onResult,
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3), // brief pause ≠ end
        localeId: _enLocaleId,
        listenOptions: SpeechListenOptions(
          onDevice: true, // strict: fails rather than going to network
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.dictation,
        ),
      );
    } catch (e) {
      debugPrint('[AsrService] listen exception: $e');
      _finish(null);
    }
    return completer.future;
  }

  /// Stop early (user tapped Tell again). Ignored if it lands within the
  /// start/stop lockout (same-tap / double-fire guard). Does NOT read the
  /// transcript here — it lets the stop→status path apply the finalize
  /// grace so the last word is included.
  Future<void> stopAndFinish() async {
    if (_state != AsrState.listening) return;
    final since = _listenStartedAt == null
        ? _startStopLockout
        : DateTime.now().difference(_listenStartedAt!);
    if (since < _startStopLockout) {
      debugPrint(
          '[AsrService] stop ignored (lockout ${since.inMilliseconds}ms)');
      return;
    }
    debugPrint('[AsrService] stop requested by user');
    try {
      await _stt.stop();
    } catch (e) {
      debugPrint('[AsrService] stop threw, scheduling finalize: $e');
      _scheduleFinalize();
    }
  }

  void _onResult(SpeechRecognitionResult r) {
    _transcript = r.recognizedWords;
    debugPrint('[AsrService] result final=${r.finalResult} '
        'text="${r.recognizedWords}"');
    if (r.finalResult) {
      // Most accurate path — includes the last word. Win immediately.
      _finalizeTimer?.cancel();
      _finish(_transcript.trim());
    }
  }

  void _onStatus(String status) {
    debugPrint('[AsrService] status: $status');
    if (status == SpeechToText.doneStatus ||
        status == SpeechToText.notListeningStatus) {
      // Do NOT finish with the current (partial) transcript. Give the
      // recognizer a grace window to emit the FINAL result; if it does,
      // _onResult finishes early and cancels this timer.
      if (_state == AsrState.listening) _scheduleFinalize();
    }
  }

  /// Wait out [_finalizeGrace] then resolve with the best transcript we
  /// have. A final result arriving first cancels this.
  void _scheduleFinalize() {
    if (_finalizeTimer != null) return;
    _finalizeTimer = Timer(_finalizeGrace, () {
      debugPrint('[AsrService] finalize grace elapsed, using best transcript');
      _finish(_transcript.trim());
    });
  }

  /// Single resolution point. Idempotent — timeout, stop, finalize timer,
  /// and final result can all race here; first one wins.
  void _finish(String? result) {
    _finalizeTimer?.cancel();
    _finalizeTimer = null;
    if (_state == AsrState.listening) _set(AsrState.idle);
    final c = _completer;
    _completer = null;
    if (c != null && !c.isCompleted) {
      final out = (result != null && result.isNotEmpty) ? result : null;
      debugPrint(
          '[AsrService] finish -> ${out == null ? "(null)" : '"$out"'}');
      c.complete(out);
    }
  }
}
