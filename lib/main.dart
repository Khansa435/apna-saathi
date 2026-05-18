import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/data/settings_repository.dart';
import 'core/providers/locale_provider.dart';
import 'core/providers/user_provider.dart';
import 'features/remember/data/diary_logger.dart';
import 'features/remember/data/file_yaad_repository.dart';
import 'features/remember/data/yaad_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Resolve the on-device stores before the first frame. Both are async
  // (path_provider) and both must outlive the whole app, so we await here
  // and hand them down as values rather than re-creating per build.
  final settings = await SettingsRepository.create();
  final YaadRepository yaad = await FileYaadRepository.create();
  final diaryLogger = DiaryLogger(yaad);

  runApp(
    MultiProvider(
      providers: [
        Provider<SettingsRepository>.value(value: settings),
        ChangeNotifierProvider(create: (_) => LocaleProvider(settings)),
        ChangeNotifierProvider(create: (_) => UserProvider(settings)),
        // Yaad: the repository (future read side) and the logger that
        // Learn/Do write through (build order §2.9).
        Provider<YaadRepository>.value(value: yaad),
        Provider<DiaryLogger>.value(value: diaryLogger),
      ],
      child: SaathiApp(firstLaunchDone: settings.hasCompletedFirstLaunch),
    ),
  );
}
