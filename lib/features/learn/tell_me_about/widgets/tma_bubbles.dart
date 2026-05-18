import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/constants/pillar.dart';
import '../../../../core/theme/app_colors.dart';
import '../tts_service.dart';

/// Photo Amber captured. Aligned to the user's side (end → right in LTR,
/// left in RTL). Shows the real captured image; the coral→amber gradient
/// box remains as the fallback when the file is missing/undecodable.
class PhotoBubble extends StatelessWidget {
  const PhotoBubble({super.key, required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 160,
          height: 160,
          child: Image.file(
            File(path),
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const _PhotoPlaceholder(),
          ),
        ),
      ),
    );
  }
}

/// Gradient fallback (also the pre-camera look) when no decodable image.
class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      height: 160,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          // Decorative; reuses Do/Remember pillar primaries.
          colors: [AppColors.doPrimary, AppColors.rememberPrimary],
        ),
      ),
      child: const Icon(
        Icons.image_outlined,
        size: 48,
        color: Colors.white70,
      ),
    );
  }
}

/// Transcribed voice question. Aligned to the user's side; dark bubble with
/// a directional tail (bottom-end corner squared, flips in RTL).
class QuestionBubble extends StatelessWidget {
  const QuestionBubble({super.key, required this.text, required this.isUrdu});

  final String text;
  final bool isUrdu;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.8,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            color: AppColors.textPrimary,
            borderRadius: BorderRadiusDirectional.only(
              topStart: Radius.circular(18),
              topEnd: Radius.circular(18),
              bottomStart: Radius.circular(18),
              bottomEnd: Radius.circular(4),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                child: Text(
                  text,
                  style: const TextStyle(fontSize: 14, color: Colors.white),
                ),
              ),
              const SizedBox(width: 10),
              Semantics(
                button: true,
                label: 'Speak question',
                child: InkWell(
                  onTap: () =>
                      TtsService.instance.speak(text, isUrdu: isUrdu),
                  customBorder: const CircleBorder(),
                  child: ListenableBuilder(
                    listenable: TtsService.instance,
                    builder: (context, _) {
                      final active =
                          TtsService.instance.speakingText == text;
                      return Icon(
                        active
                            ? Icons.volume_up
                            : Icons.volume_up_outlined,
                        size: 18,
                        color: active ? Colors.white : Colors.white70,
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Saathi is thinking…" — Saathi's side (start), soft-tint bubble with
/// 3 fading dots and italic deep-colour text.
class ThinkingBubble extends StatelessWidget {
  const ThinkingBubble({
    super.key,
    required this.text,
    this.theme = PillarTheme.learn,
  });

  final String text;

  /// Pillar palette. Defaults to Learn so Tell Me About is unchanged;
  /// Task Helper passes PillarTheme.doIt.
  final PillarTheme theme;

  @override
  Widget build(BuildContext context) {
    final learn = theme;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: learn.soft,
          borderRadius: BorderRadiusDirectional.only(
            topStart: Radius.circular(18),
            topEnd: Radius.circular(18),
            bottomStart: Radius.circular(4),
            bottomEnd: Radius.circular(18),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Dot(opacity: 1.0, theme: learn),
            const SizedBox(width: 4),
            _Dot(opacity: 0.7, theme: learn),
            const SizedBox(width: 4),
            _Dot(opacity: 0.4, theme: learn),
            const SizedBox(width: 10),
            Text(
              text,
              style: TextStyle(
                fontSize: 13,
                fontStyle: FontStyle.italic,
                color: learn.darkest,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.opacity, required this.theme});

  final double opacity;
  final PillarTheme theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.primary.withValues(alpha: opacity),
      ),
    );
  }
}
