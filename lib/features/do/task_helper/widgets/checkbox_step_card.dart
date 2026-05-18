import 'package:flutter/material.dart';

import '../../../../core/constants/pillar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../learn/tell_me_about/tts_service.dart';

/// Sequential state of one ordered step (Option A — guided flow).
enum StepCardState { active, upcoming, done }

/// Ordered-task step card. Replaces Tell Me About's number circle with a
/// checkbox. Only the [StepCardState.active] step's checkbox is tappable;
/// [StepCardState.upcoming] is greyed/disabled; [StepCardState.done] is
/// ticked + struck through. Speaker stays tappable for replay always.
class CheckboxStepCard extends StatelessWidget {
  const CheckboxStepCard({
    super.key,
    required this.text,
    required this.state,
    required this.onToggle,
    required this.onSpeak,
  });

  final String text;
  final StepCardState state;
  final VoidCallback onToggle;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    const doIt = PillarTheme.doIt;
    final upcoming = state == StepCardState.upcoming;
    final done = state == StepCardState.done;

    final card = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: upcoming ? const Color(0xFFF1F1EF) : doIt.soft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Checkbox — tappable only when this step is active.
          Semantics(
            button: state == StepCardState.active,
            checked: done,
            label: 'Mark step done',
            child: InkWell(
              onTap: state == StepCardState.active ? onToggle : null,
              customBorder: const CircleBorder(),
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: done ? doIt.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: upcoming ? Colors.black26 : doIt.primary,
                    width: 2,
                  ),
                ),
                child: done
                    ? const Icon(Icons.check, size: 18, color: Colors.white)
                    : null,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: upcoming ? Colors.black45 : doIt.darkest,
                decoration: done ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Speaker — always tappable for replay.
          Semantics(
            button: true,
            label: 'Speak step',
            child: InkWell(
              onTap: onSpeak,
              customBorder: const CircleBorder(),
              child: ListenableBuilder(
                listenable: TtsService.instance,
                builder: (context, _) {
                  final active = TtsService.instance.speakingText == text;
                  return Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: active ? doIt.primary : AppColors.card,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: active ? doIt.primary : Colors.black12,
                        width: 1,
                      ),
                    ),
                    child: Icon(
                      active ? Icons.volume_up : Icons.volume_up_outlined,
                      size: 18,
                      color: active ? Colors.white : doIt.primary,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );

    // Upcoming steps are visible but de-emphasised.
    return upcoming ? Opacity(opacity: 0.6, child: card) : card;
  }
}
