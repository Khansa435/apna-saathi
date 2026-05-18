import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/pillar.dart';
import '../../learn/tell_me_about/asr_service.dart';
import '../../learn/tell_me_about/camera_service.dart';
import '../../learn/tell_me_about/gemma_service.dart';
import '../../learn/tell_me_about/models/tma_item.dart';
import '../../learn/tell_me_about/tts_service.dart';
import '../../learn/tell_me_about/widgets/tma_action_bar.dart';
import '../../learn/tell_me_about/widgets/tma_bubbles.dart';
import '../../learn/tell_me_about/widgets/tma_empty_state.dart';
import 'task_helper_controller.dart';
import 'widgets/checkbox_step_card.dart';

/// Do → "Do it with Me". Same chat-style layout as Tell Me About, reusing
/// its widgets/services; the answer is 3 ordered steps the user ticks off
/// one at a time. Gemma is preloaded in [initState].
class TaskHelperScreen extends StatefulWidget {
  const TaskHelperScreen({super.key});

  @override
  State<TaskHelperScreen> createState() => _TaskHelperScreenState();
}

class _TaskHelperScreenState extends State<TaskHelperScreen> {
  final TaskHelperController _controller = TaskHelperController();
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_scrollToBottom);
    unawaited(GemmaService.instance.ensureLoaded());
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_scrollToBottom);
    _controller.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _onShow() async {
    final path = await CameraService.instance.capture();
    if (path == null) return;
    _controller.addPhoto(path);
  }

  Future<void> _onTell(bool isUrdu) async {
    if (isUrdu) {
      _toast('English voice only for now — Urdu voice coming soon');
      return;
    }
    final asr = AsrService.instance;
    if (asr.isListening) {
      await asr.stopAndFinish();
      return;
    }
    final transcript = await asr.listen();
    if (!mounted) return;
    if (asr.state == AsrState.unavailable) {
      _toast('Voice not available on this device');
      return;
    }
    if (transcript == null || transcript.trim().isEmpty) {
      _toast('Could not hear you, try again');
      return;
    }
    await _controller.ask(task: transcript, isUrdu: false);
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    return ChangeNotifierProvider<TaskHelperController>.value(
      value: _controller,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
            child: Column(
              children: [
                const _Header(title: 'Do it with Me'),
                const SizedBox(height: 16),
                Expanded(
                  child: Consumer<TaskHelperController>(
                    builder: (_, c, __) {
                      if (c.items.isEmpty) {
                        return const TmaEmptyState(
                          title: 'Do it with Me',
                          hint: 'Tap Tell and say what you want to do.',
                          theme: PillarTheme.doIt,
                        );
                      }
                      var lastAnswer = -1;
                      for (var i = 0; i < c.items.length; i++) {
                        if (c.items[i] is AnswerItem) lastAnswer = i;
                      }
                      return ListView.separated(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.only(bottom: 12),
                        itemCount: c.items.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 12),
                        itemBuilder: (_, i) =>
                            _itemView(c, c.items[i], i == lastAnswer, isUrdu),
                      );
                    },
                  ),
                ),
                _GemmaStatusChip(isUrdu: isUrdu),
                const _ListeningChip(),
                TmaActionBar(
                  showLabel: 'Show',
                  tellLabel: 'Tell',
                  onShow: _onShow,
                  onTell: () => _onTell(isUrdu),
                  theme: PillarTheme.doIt,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _itemView(
    TaskHelperController c,
    TmaItem item,
    bool isLatestAnswer,
    bool isUrdu,
  ) {
    return switch (item) {
      PhotoItem(:final path) => PhotoBubble(path: path),
      QuestionItem(:final text) => QuestionBubble(text: text, isUrdu: isUrdu),
      ThinkingItem() => const ThinkingBubble(
          text: 'Looking for an answer…',
          theme: PillarTheme.doIt,
        ),
      AnswerItem(:final response) => Column(
          children: [
            for (var i = 0; i < response.steps.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              CheckboxStepCard(
                text: response.steps[i].body,
                state: _stepState(c, isLatestAnswer, i + 1),
                onToggle: () =>
                    c.tickStep(i + 1, isUrdu: isUrdu),
                onSpeak: () => TtsService.instance
                    .speak(response.steps[i].body, isUrdu: isUrdu),
              ),
            ],
          ],
        ),
    };
  }

  /// Older answers (user asked multiple tasks) render fully done/static;
  /// only the latest answer is interactive.
  StepCardState _stepState(
      TaskHelperController c, bool isLatestAnswer, int stepNumber) {
    if (!isLatestAnswer) return StepCardState.done;
    if (c.completedSteps.contains(stepNumber)) return StepCardState.done;
    if (stepNumber == c.currentStep) return StepCardState.active;
    return StepCardState.upcoming;
  }
}

/// Custom header — Do pillar colour. Back arrow flips with locale.
class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    const doIt = PillarTheme.doIt;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Row(
      children: [
        Semantics(
          button: true,
          label: MaterialLocalizations.of(context).backButtonTooltip,
          child: InkWell(
            onTap: () => Navigator.of(context).maybePop(),
            customBorder: const CircleBorder(),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(
                isRtl ? Icons.arrow_forward : Icons.arrow_back,
                size: 24,
                color: doIt.darkest,
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Text(
          title,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w500,
            color: doIt.darkest,
          ),
        ),
      ],
    );
  }
}

/// "Preparing Saathi…" / retry chip — Do pillar tint.
class _GemmaStatusChip extends StatelessWidget {
  const _GemmaStatusChip({required this.isUrdu});

  final bool isUrdu;

  static const _preparingEn = 'Preparing Saathi…';
  static const _preparingUr = 'ساتھی تیار ہو رہا ہے…';
  static const _retryEn = 'Saathi could not start. Tap to retry.';
  static const _retryUr = 'ساتھی شروع نہیں ہو سکا۔ دوبارہ کوشش کے لیے دبائیں۔';

  @override
  Widget build(BuildContext context) {
    const doIt = PillarTheme.doIt;
    return ListenableBuilder(
      listenable: GemmaService.instance,
      builder: (context, _) {
        final state = GemmaService.instance.state;
        if (state == GemmaState.ready) return const SizedBox.shrink();

        final isError = state == GemmaState.error;
        final label = isError
            ? (isUrdu ? _retryUr : _retryEn)
            : (isUrdu ? _preparingUr : _preparingEn);

        final content = Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isError ? Colors.red.shade50 : doIt.soft,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isError)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              if (!isError) const SizedBox(width: 10),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: isError ? Colors.red.shade700 : doIt.darkest,
                  ),
                ),
              ),
            ],
          ),
        );

        if (!isError) return content;
        return InkWell(
          onTap: () => GemmaService.instance.ensureLoaded(),
          borderRadius: BorderRadius.circular(10),
          child: content,
        );
      },
    );
  }
}

/// "Listening…" strip — Do pillar tint.
class _ListeningChip extends StatelessWidget {
  const _ListeningChip();

  @override
  Widget build(BuildContext context) {
    const doIt = PillarTheme.doIt;
    return ListenableBuilder(
      listenable: AsrService.instance,
      builder: (context, _) {
        if (AsrService.instance.state != AsrState.listening) {
          return const SizedBox.shrink();
        }
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: doIt.soft,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Listening...',
                style: TextStyle(fontSize: 13, color: doIt.darkest),
              ),
            ],
          ),
        );
      },
    );
  }
}
