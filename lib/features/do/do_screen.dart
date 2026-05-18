import 'package:flutter/material.dart';

import 'task_helper/task_helper_screen.dart';

/// Pillar 2 — Do. Opens directly into "Do it with Me" (TaskHelperScreen),
/// the built Do feature. The feature menu was removed and What to Wear
/// deleted — this mirrors the Learn → Tell Me About pattern (a thin
/// pillar wrapper, no intermediate menu).
class DoScreen extends StatelessWidget {
  const DoScreen({super.key});

  @override
  Widget build(BuildContext context) => const TaskHelperScreen();
}
