import 'dart:math';

final Random _rand = Random();

/// Stable-enough unique id without a uuid dependency (§18). Timestamp keeps
/// ids roughly sortable; the random suffix avoids collisions within the
/// same microsecond. Optional [prefix] aids debugging ("recipe-…").
String newId([String prefix = '']) {
  final ts = DateTime.now().microsecondsSinceEpoch;
  final r = _rand.nextInt(1 << 20);
  return prefix.isEmpty ? '$ts-$r' : '$prefix-$ts-$r';
}
