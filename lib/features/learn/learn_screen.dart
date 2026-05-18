import 'package:flutter/material.dart';

import 'tell_me_about/tell_me_about_screen.dart';

/// Pillar 1 — Learn (سیکھو). Opens directly into Tell Me About, the first
/// built Learn feature (mockup 06). Sing the Lesson / Read with Me follow
/// later (build order §2.9).
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) => const TellMeAboutScreen();
}
