import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/pillar.dart';
import '../../../l10n/app_localizations.dart';
import 'asr_service.dart';
import 'camera_service.dart';
import 'gemma_service.dart';
import 'tts_service.dart';
import 'models/tma_item.dart';
import 'tell_me_about_controller.dart';
import 'widgets/tma_action_bar.dart';
import 'widgets/tma_bubbles.dart';
import 'widgets/tma_empty_state.dart';
import 'widgets/tma_step_card.dart';

/// Learn → Tell Me About (mockup 06). Chat-style history of photos + Q&A
/// with a fixed Show/Tell bar. Tell now calls on-device Gemma; camera/ASR/
/// TTS are still later passes. The model is preloaded in [initState] so
/// the first answer does not pay the ~29 s load. RTL + Nastaliq come for
/// free from the app-wide locale/theme.
class TellMeAboutScreen extends StatefulWidget {
  const TellMeAboutScreen({super.key});

  @override
  State<TellMeAboutScreen> createState() => _TellMeAboutScreenState();
}

class _TellMeAboutScreenState extends State<TellMeAboutScreen> {
  final TellMeAboutController _controller = TellMeAboutController();
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_scrollToBottom);
    // Fire-and-forget preload so the first Tell does not pay the load
    // cost. ensureLoaded never throws (state lands in the service).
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

  /// Show button. Launch the system camera; on a captured photo append
  /// it to the chat. Cancel/failure does nothing (silent, by design).
  Future<void> _onShow() async {
    final path = await CameraService.instance.capture();
    if (path == null) return;
    _controller.addPhoto(path);
  }

  /// Tell button. English: toggle ASR — tap to start listening, tap again
  /// to stop early. On a non-empty transcript, ask Gemma. Urdu voice is
  /// deferred. Every failure path shows a transient message and adds
  /// nothing to the chat history.
  Future<void> _onTell(bool isUrdu) async {
    if (isUrdu) {
      _toast('English voice only for now — Urdu voice coming soon');
      return;
    }

    final asr = AsrService.instance;
    if (asr.isListening) {
      await asr.stopAndFinish();
      return; // the in-flight listen() future (first tap) resolves below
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
    await _controller.ask(question: transcript, isUrdu: false);
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';

    return ChangeNotifierProvider<TellMeAboutController>.value(
      value: _controller,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
            child: Column(
              children: [
                _Header(title: l10n.tmaTitle),
                const SizedBox(height: 16),
                Expanded(
                  child: Consumer<TellMeAboutController>(
                    builder: (_, c, __) {
                      if (c.items.isEmpty) {
                        return TmaEmptyState(
                          title: l10n.tmaEmptyTitle,
                          hint: l10n.tmaEmptyHint,
                        );
                      }
                      return ListView.separated(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.only(bottom: 12),
                        itemCount: c.items.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 12),
                        itemBuilder: (_, i) =>
                            _itemView(c.items[i], l10n, isUrdu),
                      );
                    },
                  ),
                ),
                _GemmaStatusChip(isUrdu: isUrdu),
                const _ListeningChip(),
                TmaActionBar(
                  showLabel: l10n.tmaShow,
                  tellLabel: l10n.tmaTell,
                  onShow: _onShow,
                  onTell: () => _onTell(isUrdu),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _itemView(TmaItem item, AppLocalizations l10n, bool isUrdu) {
    return switch (item) {
      PhotoItem(:final path) => PhotoBubble(path: path),
      QuestionItem(:final text) => QuestionBubble(text: text, isUrdu: isUrdu),
      ThinkingItem() => ThinkingBubble(text: l10n.tmaThinking),
      AnswerItem(:final response) => Column(
          children: [
            for (var i = 0; i < response.steps.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              TmaStepCard(
                number: i + 1,
                text: response.steps[i].body,
                onSpeak: () => TtsService.instance
                    .speak(response.steps[i].body, isUrdu: isUrdu),
              ),
            ],
          ],
        ),
    };
  }
}

/// Custom header (not a Material AppBar) to match the mockup's exact size
/// and pillar colour. Back arrow flips with locale direction.
class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    const learn = PillarTheme.learn;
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
                color: learn.darkest,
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
            color: learn.darkest,
          ),
        ),
      ],
    );
  }
}

/// Slim, non-blocking strip above the action bar. Invisible once the
/// model is ready. While loading it shows "Preparing Saathi…"; on a load
/// error it becomes a tap-to-retry chip. The list/empty state keep
/// rendering normally underneath — this never blocks the screen.
class _GemmaStatusChip extends StatelessWidget {
  const _GemmaStatusChip({required this.isUrdu});

  final bool isUrdu;

  static const _preparingEn = 'Preparing Saathi…';
  static const _preparingUr = 'ساتھی تیار ہو رہا ہے…';
  static const _retryEn = 'Saathi could not start. Tap to retry.';
  static const _retryUr = 'ساتھی شروع نہیں ہو سکا۔ دوبارہ کوشش کے لیے دبائیں۔';

  @override
  Widget build(BuildContext context) {
    const learn = PillarTheme.learn;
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
            color: isError ? Colors.red.shade50 : learn.soft,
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
                    color: isError ? Colors.red.shade700 : learn.darkest,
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

/// Slim "Listening…" strip above the action bar — same style as
/// [_GemmaStatusChip]. Visible only while the mic is actively listening.
class _ListeningChip extends StatelessWidget {
  const _ListeningChip();

  @override
  Widget build(BuildContext context) {
    const learn = PillarTheme.learn;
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
            color: learn.soft,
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
                style: TextStyle(fontSize: 13, color: learn.darkest),
              ),
            ],
          ),
        );
      },
    );
  }
}
