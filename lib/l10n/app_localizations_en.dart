// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Apna Saathi';

  @override
  String get languagePickerTitle => 'Choose a language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageUrdu => 'اردو';

  @override
  String get continueLabel => 'Continue';

  @override
  String get nameEntryTitle => 'What should Saathi call you?';

  @override
  String get nameEntryHint => 'Your name';

  @override
  String greeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get tapAndSpeak => 'Tap and speak';

  @override
  String get learnTitle => 'Learn';

  @override
  String get learnSubtitle => 'Grow your skills';

  @override
  String get doTitle => 'Do';

  @override
  String get doSubtitle => 'Help in the moment';

  @override
  String get rememberTitle => 'Remember';

  @override
  String get rememberSubtitle => 'Saathi remembers for you';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get sayItAgain => 'Say it again';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get tmaTitle => 'Tell Me About';

  @override
  String get tmaEmptyTitle => 'Show me or tell me';

  @override
  String get tmaEmptyHint =>
      'Tap the camera to take a picture, or tap the mic to ask a question.';

  @override
  String get tmaThinking => 'Saathi is thinking…';

  @override
  String get tmaShow => 'Show';

  @override
  String get tmaTell => 'Tell';

  @override
  String get whatToWearTitle => 'What to wear';

  @override
  String get wtwWeatherQuestion => 'How is the weather today?';

  @override
  String get bandHot => 'Hot';

  @override
  String get bandMild => 'Mild';

  @override
  String get bandCool => 'Cool';

  @override
  String get bandCold => 'Cold';

  @override
  String get wtwIdentifyButton => 'Show Saathi the clothing';

  @override
  String get wtwGarmentTempHint => 'Type the clothing name — temporary';

  @override
  String get wtwTellMe => 'Tell me';

  @override
  String get wtwStep1Name => 'Today\'s weather';

  @override
  String wtwStep1Body(String band) {
    return 'Today it is $band.';
  }

  @override
  String get wtwStep2Name => 'This clothing';

  @override
  String wtwStep2Body(String garment) {
    return 'This is the $garment.';
  }

  @override
  String get wtwStep3Name => 'What to do';

  @override
  String get wtwStep3Hot => 'It is hot today. Choose something light and airy.';

  @override
  String get wtwStep3Mild => 'The weather is pleasant. This is fine to wear.';

  @override
  String get wtwStep3Cool =>
      'It is a little cool. Add something warm if you go out.';

  @override
  String get wtwStep3Cold => 'It is cold. Wear something thick and warm.';

  @override
  String get cookWithMeTitle => 'Cook with me';

  @override
  String get recipeVaultEmpty => 'No recipes yet';

  @override
  String get addRecipe => 'Add a new recipe';

  @override
  String recipeStepsCount(int count) {
    return '$count steps';
  }

  @override
  String get answerFallback => 'Let\'s look at this together.';

  @override
  String get tmaStep1Name => 'What is it?';

  @override
  String get tmaStep2Name => 'Where is it from?';

  @override
  String get tmaStep3Name => 'How do we use it?';

  @override
  String get itoStep1Name => 'What this is';

  @override
  String get itoStep2Name => 'What I can see';

  @override
  String get itoStep3Name => 'What to do';

  @override
  String get verdictFresh => 'fresh';

  @override
  String get verdictRipe => 'ripe';

  @override
  String get verdictSpoiled => 'spoiled';

  @override
  String get verdictMismatched => 'mismatched';

  @override
  String get verdictFine => 'fine';

  @override
  String get verdictUnsure => 'not sure';
}
