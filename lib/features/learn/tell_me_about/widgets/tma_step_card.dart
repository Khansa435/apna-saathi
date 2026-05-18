import 'package:flutter/material.dart';

import '../../../../core/constants/pillar.dart';
import '../../../../core/theme/app_colors.dart';
import '../tts_service.dart';

/// One numbered answer step. Layout flips with locale: number on the start
/// side, speaker on the end side, text in the middle (Row + Directionality).
/// Numerals stay English digits per spec; TTS handles spoken Urdu later.
class TmaStepCard extends StatelessWidget {
  const TmaStepCard({
    super.key,
    required this.number,
    required this.text,
    required this.onSpeak,
  });

  final int number;
  final String text;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    const learn = PillarTheme.learn;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: learn.soft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: learn.primary,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.white,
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
                color: learn.darkest,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Semantics(
            button: true,
            label: 'Speak step $number',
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
                      color: active ? learn.primary : AppColors.card,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: active
                            ? learn.primary
                            : AppColors.learnSoftEdge,
                        width: 1,
                      ),
                    ),
                    child: Icon(
                      active
                          ? Icons.volume_up
                          : Icons.volume_up_outlined,
                      size: 18,
                      color: active ? Colors.white : learn.primary,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
