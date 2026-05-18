// DEV ONLY. Intentionally ugly, unthemed, not localized, not in Routes.
// Reached only via long-press on the home wordmark. Proves on-device
// flutter_gemma inference works on the Infinix mt6768 before we wire
// Gemma into Tell Me About. Do not ship this screen to users.
//
// flutter_gemma 0.15.2 modern API:
//   FlutterGemma.initialize()  (once)
//   FlutterGemma.installModel(modelType:, fileType: ModelFileType.litertlm)
//       .fromFile(path).install()      // registers external path, no copy
//   FlutterGemma.getActiveModel(maxTokens:, preferredBackend:)
//   model.createChat() -> chat.generateChatResponseAsync()  (Stream<ModelResponse>)
//
// Backend is now selectable (CPU/GPU/NPU) to chase the
// "Failed to invoke the compiled model" executor error: a .litertlm is
// compiled for a specific backend and flutter_gemma 0.15.2 exposes NO
// API to inspect that before load — only trial works.

import 'package:flutter/material.dart';
import 'package:flutter_gemma/flutter_gemma.dart';
import 'package:path_provider/path_provider.dart';

import '../../shared/three_step_response.dart';
import '../learn/tell_me_about/gemma_service.dart';

class GemmaSmokeTestScreen extends StatefulWidget {
  const GemmaSmokeTestScreen({super.key});

  @override
  State<GemmaSmokeTestScreen> createState() => _GemmaSmokeTestScreenState();
}

class _GemmaSmokeTestScreenState extends State<GemmaSmokeTestScreen> {
  // Model file placed in the app's external files dir by adb.
  static const _modelFileName = 'gemma-4-E2B-it.litertlm';
  static const _prompt = 'Tell me about figs in 3 short simple sentences.';

  // ModelType the inference call uses. NOTE: 0.15.2 added a dedicated
  // ModelType.gemma4 ("Gemma 4 E2B/E4B"); our file is gemma-4-E2B. We
  // keep gemmaIt here so it stays constant across backend A/B tests —
  // change deliberately, not as a hidden variable.
  static const _modelType = ModelType.gemma4;

  // Persist across taps AND screen re-entry so repeat runs skip the
  // expensive model load. initialize() is process-wide, call it once.
  static bool _sdkInitialized = false;
  static InferenceModel? _model;
  // Backend the currently-cached _model was loaded with. If a different
  // backend is requested we must close + reload (a .litertlm is bound to
  // one compiled backend).
  static PreferredBackend? _loadedBackend;

  // --- Section A: GemmaService path (the real Tell Me About backend) ---
  final TextEditingController _testCtrl = TextEditingController();
  bool _testRunning = false;
  List<String> _testBodies = const [];
  String? _testError;
  Duration? _testMs;

  @override
  void dispose() {
    _testCtrl.dispose();
    super.dispose();
  }

  Future<void> _runServiceTest() async {
    final q = _testCtrl.text.trim();
    if (q.isEmpty || _testRunning) return;
    setState(() {
      _testRunning = true;
      _testError = null;
      _testBodies = const [];
      _testMs = null;
    });
    final sw = Stopwatch()..start();
    try {
      final ThreeStepResponse r =
          await GemmaService.instance.generateThreeSteps(q);
      sw.stop();
      setState(() {
        _testMs = sw.elapsed;
        _testBodies = r.steps.map((s) => s.body).toList();
      });
    } catch (e) {
      sw.stop();
      setState(() {
        _testMs = sw.elapsed;
        _testError = e.toString();
      });
    } finally {
      setState(() => _testRunning = false);
    }
  }

  // --- Section B: raw backend diagnostics (CPU/GPU/NPU) ---
  bool _running = false;
  PreferredBackend? _selected;
  String _status = 'Idle. Pick a backend to run.';
  String? _resolvedPath;
  Duration? _loadTime;
  Duration? _firstTokenTime;
  Duration? _totalTime;
  String _response = '';
  String _thinking = '';
  String? _error;
  String? _stack;

  Future<void> _run(PreferredBackend backend) async {
    setState(() {
      _running = true;
      _selected = backend;
      _error = null;
      _stack = null;
      _response = '';
      _thinking = '';
      _loadTime = null;
      _firstTokenTime = null;
      _totalTime = null;
      _status = 'Starting (${backend.name})…';
    });

    try {
      if (!_sdkInitialized) {
        setState(() => _status = 'Initializing flutter_gemma SDK…');
        await FlutterGemma.initialize();
        _sdkInitialized = true;
      }

      // Backend switch (or first load) requires a fresh model: a
      // .litertlm is compiled for one backend, so the cached model from
      // a different backend can't be reused.
      if (_model != null && _loadedBackend != backend) {
        setState(() => _status =
            'Backend changed ($_loadedBackend → ${backend.name}); '
            'closing old model…');
        try {
          await _model!.close();
        } catch (_) {/* best effort */}
        _model = null;
        _loadedBackend = null;
      }

      if (_model == null) {
        setState(() => _status = 'Resolving model path…');
        final dir = await getExternalStorageDirectory();
        if (dir == null) {
          throw StateError('getExternalStorageDirectory() returned null');
        }
        final path = '${dir.path}/$_modelFileName';
        _resolvedPath = path;
        setState(() =>
            _status = 'Installing (registering) model:\n$path');

        final loadSw = Stopwatch()..start();
        await FlutterGemma.installModel(
          modelType: _modelType,
          fileType: ModelFileType.litertlm,
        ).fromFile(path).install();

        setState(() =>
            _status = 'Loading model (${backend.name})… can take a while');
        _model = await FlutterGemma.getActiveModel(
          maxTokens: 512,
          preferredBackend: backend,
        );
        _loadedBackend = backend;
        loadSw.stop();
        setState(() => _loadTime = loadSw.elapsed);
      } else {
        setState(() =>
            _status = 'Model already loaded (${backend.name}), reusing.');
      }

      final chat = await _model!.createChat();
      await chat.addQueryChunk(Message.text(text: _prompt, isUser: true));

      setState(() => _status = 'Generating (${backend.name})…');
      final totalSw = Stopwatch()..start();
      Duration? firstToken;

      await for (final ModelResponse r in chat.generateChatResponseAsync()) {
        firstToken ??= totalSw.elapsed;
        if (r is TextResponse) {
          setState(() {
            _firstTokenTime = firstToken;
            _response += r.token;
          });
        } else if (r is ThinkingResponse) {
          setState(() {
            _firstTokenTime = firstToken;
            _thinking += r.content;
          });
        }
      }
      totalSw.stop();

      setState(() {
        _totalTime = totalSw.elapsed;
        _status = 'Done (${backend.name}).';
      });
    } catch (e, st) {
      // A failed load/inference must not leave a half-built model cached.
      _model = null;
      _loadedBackend = null;
      setState(() {
        _status = 'Failed (${backend.name}).';
        _error = e.toString();
        _stack = st.toString();
      });
    } finally {
      setState(() => _running = false);
    }
  }

  String _fmt(Duration? d) =>
      d == null ? '—' : '${(d.inMilliseconds / 1000).toStringAsFixed(1)} s';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gemma smoke test')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== Section A: GemmaService (real Tell Me About backend) =====
            const Text('Section A — GemmaService (gemma4 + GPU)',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            TextField(
              controller: _testCtrl,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Test question',
                hintText: 'e.g. What is a fig?',
              ),
              onSubmitted: (_) => _runServiceTest(),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _testRunning ? null : _runServiceTest,
              child: Text(_testRunning
                  ? 'Asking…'
                  : 'Send test question'),
            ),
            const SizedBox(height: 8),
            Text('Service state: ${GemmaService.instance.state.name}'
                '${_testMs == null ? "" : "  •  ${_fmt(_testMs)}"}'),
            for (var i = 0; i < _testBodies.length; i++)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: SelectableText('${i + 1}. ${_testBodies[i]}'),
              ),
            if (_testError != null)
              SelectableText('Service error: $_testError',
                  style: const TextStyle(color: Colors.red)),
            const Divider(height: 36),
            // ===== Section B: raw backend diagnostics =====
            const Text('Section B — raw backend diagnostics',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final b in PreferredBackend.values)
                  ElevatedButton(
                    onPressed: _running ? null : () => _run(b),
                    child: Text('Run with ${b.name.toUpperCase()}'),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Status: $_status'),
            const SizedBox(height: 8),
            Text('Selected backend: ${_selected?.name ?? "—"}'),
            Text('Loaded model backend: ${_loadedBackend?.name ?? "—"}'),
            if (_resolvedPath != null) Text('Path: $_resolvedPath'),
            const SizedBox(height: 8),
            Text('Loaded in: ${_fmt(_loadTime)}'),
            Text('First token in: ${_fmt(_firstTokenTime)}'),
            Text('Total: ${_fmt(_totalTime)}'),
            const Divider(height: 32),
            // --- Diagnostics: real enum values from flutter_gemma 0.15.2 ---
            const Text('Diagnostics',
                style: TextStyle(fontWeight: FontWeight.bold)),
            Text('PreferredBackend.values: '
                '${PreferredBackend.values.map((e) => e.name).join(", ")}'),
            Text('ModelType.values: '
                '${ModelType.values.map((e) => e.name).join(", ")}'),
            Text('ModelType passed to load: ${_modelType.name} '
                '(note: a dedicated "gemma4" value also exists)'),
            const Text('Compiled-backend inspection: NOT exposed by '
                'flutter_gemma 0.15.2 — no pre-load API; backend is only '
                'known by attempting the load.'),
            const Divider(height: 32),
            const Text('Response:'),
            const SizedBox(height: 4),
            SelectableText(_response.isEmpty ? '(none yet)' : _response),
            if (_thinking.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text('Thinking trace:'),
              const SizedBox(height: 4),
              SelectableText(_thinking,
                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
            if (_error != null) ...[
              const Divider(height: 32),
              const Text('ERROR:',
                  style: TextStyle(
                      color: Colors.red, fontWeight: FontWeight.bold)),
              SelectableText(_error!,
                  style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 8),
              const Text('Stack:', style: TextStyle(color: Colors.red)),
              SelectableText(_stack ?? '(none)',
                  style: const TextStyle(color: Colors.red, fontSize: 11)),
            ],
          ],
        ),
      ),
    );
  }
}
