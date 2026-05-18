import 'package:flutter/material.dart';

import '../../../../core/constants/pillar.dart';
import '../../../../core/theme/app_colors.dart';

/// Fixed bottom bar: Show (filled primary, camera) + Tell (outlined primary,
/// mic). Equal flex, 14px gap, 1px top border, 12px top padding (spec).
class TmaActionBar extends StatelessWidget {
  const TmaActionBar({
    super.key,
    required this.showLabel,
    required this.tellLabel,
    required this.onShow,
    required this.onTell,
    this.theme = PillarTheme.learn,
  });

  final String showLabel;
  final String tellLabel;
  final VoidCallback onShow;
  final VoidCallback onTell;

  /// Pillar palette. Defaults to Learn so existing Tell Me About call
  /// sites render pixel-identical; Task Helper passes PillarTheme.doIt.
  final PillarTheme theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 12),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.hairline, width: 1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ActionButton(
              icon: Icons.photo_camera_outlined,
              label: showLabel,
              filled: true,
              onTap: onShow,
              theme: theme,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: _ActionButton(
              icon: Icons.mic_none_rounded,
              label: tellLabel,
              filled: false,
              onTap: onTell,
              theme: theme,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.filled,
    required this.onTap,
    required this.theme,
  });

  final IconData icon;
  final String label;
  final bool filled;
  final VoidCallback onTap;
  final PillarTheme theme;

  @override
  Widget build(BuildContext context) {
    final learn = theme;
    final fg = filled ? Colors.white : learn.darkest;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: filled ? learn.primary : AppColors.card,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            decoration: BoxDecoration(
              color: filled ? learn.primary : AppColors.card,
              borderRadius: BorderRadius.circular(18),
              border: filled
                  ? null
                  : Border.all(color: learn.primary, width: 2),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 32,
                  color: filled ? Colors.white : learn.primary,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
