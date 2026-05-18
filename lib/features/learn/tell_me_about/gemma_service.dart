import 'package:flutter/foundation.dart';
import 'package:flutter_gemma/flutter_gemma.dart';
import 'package:path_provider/path_provider.dart';

import '../../../shared/three_step_response.dart';

/// Load lifecycle of the on-device model. Drives the non-blocking UI
/// indicator (the screen listens to this service as a [ChangeNotifier]).
enum GemmaState { idle, loading, ready, error }

/// Process-lifetime singleton wrapping flutter_gemma 0.15.2.
///
/// Proven combo on the Infinix mt6768: [ModelType.gemma4] +
/// [PreferredBackend.gpu] + `.litertlm`. Model loads once (~29 s) and is
/// reused for the whole session — never disposed, so navigating away and
/// back does not re-pay the load. Generation is serialized and uses a
/// fresh chat per call (the pattern the smoke test proved reliable).
class GemmaService extends ChangeNotifier {
  GemmaService._();
  static final GemmaService instance = GemmaService._();

  static const _modelFileName = 'gemma-4-E2B-it.litertlm';
  static const _modelType = ModelType.gemma4;
  static const _backend = PreferredBackend.gpu;
  static const _maxTokens = 512;

  GemmaState _state = GemmaState.idle;
  GemmaState get state => _state;
  bool get isLoaded => _state == GemmaState.ready;
  bool get isLoading => _state == GemmaState.loading;

  Object? _lastError;
  Object? get lastError => _lastError;

  InferenceModel? _model;
  InferenceChat? _chat;
  Future<void>? _loadFuture;
  bool _generating = false;

  // Whether the loaded model has vision flags. Upgraded once, on the
  // first photo question, then kept for the session.
  bool _visionEnabled = false;
  // Monotonic load token. If a newer load supersedes an in-flight one
  // (e.g. the text preload still running when vision is requested), the
  // stale load discards its result instead of clobbering the model.
  int _loadGen = 0;

  void _set(GemmaState s, {Object? error}) {
    _state = s;
    _lastError = error;
    notifyListeners();
  }

  /// Idempotent + de-duped. The initState preload and an early user tap
  /// share one in-flight load. Never throws (errors land in [state] /
  /// [lastError]); a failed load clears the future so a retry can re-run.
  Future<void> ensureLoaded() {
    if (_state == GemmaState.ready) return Future<void>.value();
    return _loadFuture ??= _load();
  }

  Future<void> _load() async {
    final myGen = ++_loadGen;
    _set(GemmaState.loading);
    try {
      await FlutterGemma.initialize();
      final dir = await getExternalStorageDirectory();
      if (dir == null) {
        throw StateError('getExternalStorageDirectory() returned null');
      }
      final path = '${dir.path}/$_modelFileName';
      await FlutterGemma.installModel(
        modelType: _modelType,
        fileType: ModelFileType.litertlm,
      ).fromFile(path).install();
      final model = await FlutterGemma.getActiveModel(
        maxTokens: _maxTokens,
        preferredBackend: _backend,
        supportImage: _visionEnabled,
        maxNumImages: _visionEnabled ? 1 : null,
      );
      if (myGen != _loadGen) {
        // A newer load (vision upgrade) superseded this one — discard.
        debugPrint('[GemmaService] stale load #$myGen discarded');
        try {
          await model.close();
        } catch (_) {}
        return;
      }
      _model = model;
      debugPrint('[GemmaService] model ready (vision=$_visionEnabled)');
      _set(GemmaState.ready);
    } catch (e) {
      if (myGen != _loadGen) return;
      _model = null;
      _loadFuture = null; // allow a later retry
      _set(GemmaState.error, error: e);
    }
  }

  /// First photo question reloads the model with image support. The
  /// existing "Preparing Saathi…" chip shows during the ~30 s reload.
  /// Once upgraded the vision model serves BOTH image and text turns —
  /// no further reload for the session.
  Future<void> _upgradeToVision() async {
    if (_visionEnabled) {
      await ensureLoaded(); // already vision (or reload after an error)
      return;
    }
    debugPrint('[GemmaService] upgrading model to vision…');
    await _closeChat();
    // Close the MODEL too: its onClose nulls flutter_gemma's internal
    // _initializedModel/_initCompleter/_lastActiveInferenceSpec, so the
    // next getActiveModel can't hit the "Reusing existing model instance"
    // branch (keyed only on spec name) and actually rebuilds a fresh
    // native engine with supportImage:true. Without this the cached
    // text-only engine (max_num_images:0) is returned → SIGSEGV.
    try {
      await _model?.close();
    } catch (e) {
      debugPrint('[GemmaService] model close ignored: $e');
    }
    _model = null;
    _loadFuture = null;
    _visionEnabled = true;
    _set(GemmaState.idle); // chip shows "Preparing…" again
    await ensureLoaded();
  }

  /// Text-only path. Always resolves to a valid 3-step response.
  Future<ThreeStepResponse> generateThreeSteps(
    String userQuestion, {
    bool isUrdu = false,
  }) =>
      _generate(
        prompt: _buildPrompt(userQuestion, isUrdu: isUrdu),
        isUrdu: isUrdu,
      );

  /// Vision path: photo + question → 3 steps. First call triggers the
  /// one-time vision reload. Always resolves to a valid 3-step response.
  Future<ThreeStepResponse> generateThreeStepsWithImage(
    String userQuestion,
    Uint8List imageBytes, {
    bool isUrdu = false,
  }) =>
      _generate(
        prompt: _buildVisionPrompt(userQuestion, isUrdu: isUrdu),
        imageBytes: imageBytes,
        isUrdu: isUrdu,
      );

  /// Ordered-task path (Do → "Do it with Me"): 3 sequential steps for a
  /// task. Text-only, reuses the proven [_generate] core. Always resolves
  /// to a valid 3-step response.
  Future<ThreeStepResponse> generateThreeOrderedSteps(
    String userTask, {
    bool isUrdu = false,
  }) =>
      _generate(
        prompt: _buildOrderedPrompt(userTask, isUrdu: isUrdu),
        isUrdu: isUrdu,
      );

  /// Shared core for both paths. On any failure (load, empty/garbled
  /// output, concurrent call, image processing) returns [fallbackResponse].
  Future<ThreeStepResponse> _generate({
    required String prompt,
    Uint8List? imageBytes,
    required bool isUrdu,
  }) async {
    if (_generating) return fallbackResponse(isUrdu);
    _generating = true;
    try {
      if (imageBytes != null) {
        await _upgradeToVision(); // one-time vision reload, then cached
      } else {
        await ensureLoaded();
      }
      final model = _model;
      if (model == null) return fallbackResponse(isUrdu);

      // Free the previous chat's native LiteRT-LM session before opening
      // a new one. Without this, the 2nd+ createChat() on the same model
      // inherits stale native state and returns truncated garbage (the
      // "It" + fallback-padding bug).
      await _closeChat();

      final chat = await model.createChat(supportImage: _visionEnabled);
      _chat = chat;

      final Message msg;
      if (imageBytes != null) {
        // README warns: raw images corrupt the vision encoder ("repeating
        // text patterns"). Always run through the plugin's ImageProcessor.
        final processed = await ImageProcessor.processImage(imageBytes);
        msg = Message.withImage(
          text: prompt,
          imageBytes: processed.processedBytes,
          isUser: true,
        );
      } else {
        msg = Message.text(text: prompt, isUser: true);
      }
      await chat.addQueryChunk(msg);

      final buffer = StringBuffer();
      await for (final ModelResponse r in chat.generateChatResponseAsync()) {
        if (r is TextResponse) {
          buffer.write(r.token);
        }
        // ThinkingResponse intentionally discarded — gemma4 may emit a
        // reasoning trace that must never leak into the answer.
      }

      final raw = buffer.toString();
      debugPrint(
          '[GemmaService] raw model output >>>\n$raw\n<<< end raw output');

      return _parseThreeSteps(raw, isUrdu) ?? fallbackResponse(isUrdu);
    } catch (e) {
      debugPrint('[GemmaService] generate error: $e');
      await _closeChat(); // drop the possibly-broken session
      return fallbackResponse(isUrdu);
    } finally {
      _generating = false;
    }
  }

  /// Close + drop the active chat's native session. Safe with no active
  /// chat. Never throws — a close failure must not break the next call.
  Future<void> _closeChat() async {
    final chat = _chat;
    _chat = null;
    if (chat == null) return;
    try {
      await chat.session.close();
    } catch (e) {
      debugPrint('[GemmaService] chat close ignored: $e');
    }
  }

  String _buildPrompt(String q, {required bool isUrdu}) =>
      (isUrdu ? _promptUr : _promptEn).replaceFirst('{QUESTION}', q);

  String _buildVisionPrompt(String q, {required bool isUrdu}) =>
      (isUrdu ? _visionPromptUr : _visionPromptEn)
          .replaceFirst('{QUESTION}', q);

  String _buildOrderedPrompt(String q, {required bool isUrdu}) =>
      (isUrdu ? _orderedPromptUr : _orderedPromptEn)
          .replaceFirst('{TASK}', q);

  /// Strip list/markdown noise a small model tends to add.
  String _cleanLine(String s) => s
      .trim()
      .replaceFirst(RegExp(r'^\s*(?:[-*•]|\d+[.)])\s*'), '')
      .replaceAll(RegExp(r'^[*_"“”]+|[*_"“”]+$'), '')
      .trim();

  /// Coerce free model text into exactly 3 plain sentences (body only,
  /// no subtitles). Never throws — [ThreeStepResponse] asserts exactly 3,
  /// so we truncate extra and pad short with the localized fallback lines.
  ThreeStepResponse? _parseThreeSteps(String raw, bool isUrdu) {
    final text = raw.trim();
    if (text.isEmpty) return null;

    var parts = text
        .split(RegExp(r'[\r\n]+'))
        .map(_cleanLine)
        .where((s) => s.isNotEmpty)
        .toList();

    // No clear line breaks → split on sentence enders (incl. Urdu ۔).
    if (parts.length < 3) {
      parts = text
          .replaceAll(RegExp(r'[\r\n]+'), ' ')
          .split(RegExp(r'(?<=[.!?۔])\s+'))
          .map(_cleanLine)
          .where((s) => s.isNotEmpty)
          .toList();
    }
    if (parts.isEmpty) return null;

    final pad = isUrdu ? _fallbackUr : _fallbackEn;
    final steps = <StepCard>[
      for (var i = 0; i < 3; i++)
        StepCard(subtitle: '', body: i < parts.length ? parts[i] : pad[i]),
    ];
    return ThreeStepResponse(steps);
  }

  /// Single source of truth for the failure answer (the controller's
  /// defensive catch reuses this so there is only one fallback wording).
  ThreeStepResponse fallbackResponse(bool isUrdu) {
    final l = isUrdu ? _fallbackUr : _fallbackEn;
    return ThreeStepResponse([
      StepCard(subtitle: '', body: l[0]),
      StepCard(subtitle: '', body: l[1]),
      StepCard(subtitle: '', body: l[2]),
    ]);
  }

  // --- Prompt templates. {QUESTION} is the only variable. Urdu is in
  // Unicode logical order (verified by code-point dump). ---

  static const _promptEn =
      'You are Saathi, a gentle helper for a young adult who has an '
      'intellectual disability.\n\n'
      'Answer this question: "{QUESTION}"\n\n'
      'Follow these rules exactly:\n'
      '- Reply with exactly 3 sentences.\n'
      '- Put each sentence on its own line.\n'
      '- Use very simple, kind, everyday words a child could understand.\n'
      '- Each sentence says one true, helpful thing about the question.\n'
      '- No greetings, no titles, no numbers, no lists, no extra text — '
      'only the 3 sentences.';

  static const _promptUr =
      'آپ ساتھی ہیں، ایک ذہنی معذوری رکھنے والے نوجوان کے لیے ایک نرم مددگار۔'
      '\n\n'
      'اس سوال کا جواب دیں: "{QUESTION}"\n\n'
      'ان اصولوں پر بالکل عمل کریں:\n'
      '- ٹھیک تین جملوں میں جواب دیں۔\n'
      '- ہر جملہ اپنی الگ سطر میں لکھیں۔\n'
      '- بہت آسان، مہربان، روزمرہ کے الفاظ استعمال کریں جو ایک بچہ بھی سمجھ سکے۔\n'
      '- ہر جملہ سوال کے بارے میں ایک سچی اور مددگار بات بتائے۔\n'
      '- کوئی سلام، کوئی عنوان، کوئی نمبر، کوئی فہرست، کوئی اضافی الفاظ نہیں — صرف تین جملے۔';

  // Vision prompt (photo + question). English verbatim from the approved
  // spec; Urdu is code-point-verified logical order.
  static const _visionPromptEn =
      'You are Saathi, a gentle helper for a young adult who has an '
      'intellectual disability.\n\n'
      'The user took a photo and asked: "{QUESTION}"\n\n'
      'Look at the photo and answer.\n\n'
      'Follow these rules exactly:\n'
      '- Reply with exactly 3 sentences.\n'
      '- Put each sentence on its own line.\n'
      '- Use very simple, kind, everyday words a child could understand.\n'
      '- Each sentence says one true, helpful thing about what is in '
      'the photo.\n'
      '- No greetings, no titles, no numbers, no lists, no extra text — '
      'only the 3 sentences.';

  static const _visionPromptUr =
      'آپ ساتھی ہیں، ایک ذہنی معذوری رکھنے والے نوجوان کے لیے ایک نرم مددگار۔'
      '\n\n'
      'صارف نے ایک تصویر لی اور پوچھا: "{QUESTION}"\n\n'
      'تصویر کو دیکھیں اور جواب دیں۔\n\n'
      'ان اصولوں پر بالکل عمل کریں:\n'
      '- ٹھیک تین جملوں میں جواب دیں۔\n'
      '- ہر جملہ اپنی الگ سطر میں لکھیں۔\n'
      '- بہت آسان، مہربان، روزمرہ کے الفاظ استعمال کریں جو ایک بچہ بھی سمجھ سکے۔\n'
      '- ہر جملہ تصویر میں جو ہے اس کے بارے میں ایک سچی اور مددگار بات بتائے۔\n'
      '- کوئی سلام، کوئی عنوان، کوئی نمبر، کوئی فہرست، کوئی اضافی الفاظ نہیں — صرف تین جملے۔';

  // Ordered-task prompt ("Do it with Me"). English verbatim from the
  // approved spec; Urdu is code-point-verified logical order.
  static const _orderedPromptEn =
      'You are Saathi, a gentle helper for a young adult who has an '
      'intellectual disability.\n\n'
      'The user wants help with this task: "{TASK}"\n\n'
      'Give exactly 3 ordered steps to complete the task.\n\n'
      'Follow these rules exactly:\n'
      '- Reply with exactly 3 sentences.\n'
      '- Put each sentence on its own line.\n'
      '- Each sentence is one step in order: first step, second step, '
      'third step.\n'
      '- Use very simple, kind, everyday words a child could understand.\n'
      '- Each step is one clear action the user does.\n'
      '- No greetings, no titles, no numbers, no lists, no extra text — '
      'only the 3 sentences.';

  static const _orderedPromptUr =
      'آپ ساتھی ہیں، ایک ذہنی معذوری رکھنے والے نوجوان کے لیے ایک نرم مددگار۔'
      '\n\n'
      'صارف اس کام میں مدد چاہتا ہے: "{TASK}"\n\n'
      'کام مکمل کرنے کے لیے ٹھیک تین ترتیب وار قدم بتائیں۔\n\n'
      'ان اصولوں پر بالکل عمل کریں:\n'
      '- ٹھیک تین جملوں میں جواب دیں۔\n'
      '- ہر جملہ اپنی الگ سطر میں لکھیں۔\n'
      '- ہر جملہ ترتیب میں ایک قدم ہے: پہلا قدم، دوسرا قدم، تیسرا قدم۔\n'
      '- بہت آسان، مہربان، روزمرہ کے الفاظ استعمال کریں جو ایک بچہ بھی سمجھ سکے۔\n'
      '- ہر قدم ایک واضح کام ہے جو صارف کرتا ہے۔\n'
      '- کوئی سلام، کوئی عنوان، کوئی نمبر، کوئی فہرست، کوئی اضافی الفاظ نہیں — صرف تین جملے۔';

  static const _fallbackEn = <String>[
    'Sorry, I cannot answer right now.',
    'Please try again in a moment.',
    'I am still here to help you.',
  ];

  static const _fallbackUr = <String>[
    'معذرت، میں ابھی جواب نہیں دے سکتا۔',
    'براہ کرم تھوڑی دیر بعد دوبارہ کوشش کریں۔',
    'میں اب بھی آپ کی مدد کے لیے یہاں ہوں۔',
  ];
}
