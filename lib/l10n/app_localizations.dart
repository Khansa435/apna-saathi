import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur'),
  ];

  /// App name, both locales use the wordmark.
  ///
  /// In en, this message translates to:
  /// **'Apna Saathi'**
  String get appName;

  /// No description provided for @languagePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a language'**
  String get languagePickerTitle;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageUrdu.
  ///
  /// In en, this message translates to:
  /// **'اردو'**
  String get languageUrdu;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @nameEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'What should Saathi call you?'**
  String get nameEntryTitle;

  /// No description provided for @nameEntryHint.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get nameEntryHint;

  /// Home screen greeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String greeting(String name);

  /// Label under the home microphone button.
  ///
  /// In en, this message translates to:
  /// **'Tap and speak'**
  String get tapAndSpeak;

  /// No description provided for @learnTitle.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get learnTitle;

  /// No description provided for @learnSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Grow your skills'**
  String get learnSubtitle;

  /// No description provided for @doTitle.
  ///
  /// In en, this message translates to:
  /// **'Do'**
  String get doTitle;

  /// No description provided for @doSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Help in the moment'**
  String get doSubtitle;

  /// No description provided for @rememberTitle.
  ///
  /// In en, this message translates to:
  /// **'Remember'**
  String get rememberTitle;

  /// No description provided for @rememberSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Saathi remembers for you'**
  String get rememberSubtitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @sayItAgain.
  ///
  /// In en, this message translates to:
  /// **'Say it again'**
  String get sayItAgain;

  /// Placeholder text on feature shells not yet built.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// Learn → Tell Me About screen title.
  ///
  /// In en, this message translates to:
  /// **'Tell Me About'**
  String get tmaTitle;

  /// No description provided for @tmaEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Show me or tell me'**
  String get tmaEmptyTitle;

  /// No description provided for @tmaEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the camera to take a picture, or tap the mic to ask a question.'**
  String get tmaEmptyHint;

  /// No description provided for @tmaThinking.
  ///
  /// In en, this message translates to:
  /// **'Saathi is thinking…'**
  String get tmaThinking;

  /// No description provided for @tmaShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get tmaShow;

  /// No description provided for @tmaTell.
  ///
  /// In en, this message translates to:
  /// **'Tell'**
  String get tmaTell;

  /// No description provided for @whatToWearTitle.
  ///
  /// In en, this message translates to:
  /// **'What to wear'**
  String get whatToWearTitle;

  /// No description provided for @wtwWeatherQuestion.
  ///
  /// In en, this message translates to:
  /// **'How is the weather today?'**
  String get wtwWeatherQuestion;

  /// No description provided for @bandHot.
  ///
  /// In en, this message translates to:
  /// **'Hot'**
  String get bandHot;

  /// No description provided for @bandMild.
  ///
  /// In en, this message translates to:
  /// **'Mild'**
  String get bandMild;

  /// No description provided for @bandCool.
  ///
  /// In en, this message translates to:
  /// **'Cool'**
  String get bandCool;

  /// No description provided for @bandCold.
  ///
  /// In en, this message translates to:
  /// **'Cold'**
  String get bandCold;

  /// No description provided for @wtwIdentifyButton.
  ///
  /// In en, this message translates to:
  /// **'Show Saathi the clothing'**
  String get wtwIdentifyButton;

  /// No description provided for @wtwGarmentTempHint.
  ///
  /// In en, this message translates to:
  /// **'Type the clothing name — temporary'**
  String get wtwGarmentTempHint;

  /// No description provided for @wtwTellMe.
  ///
  /// In en, this message translates to:
  /// **'Tell me'**
  String get wtwTellMe;

  /// No description provided for @wtwStep1Name.
  ///
  /// In en, this message translates to:
  /// **'Today\'s weather'**
  String get wtwStep1Name;

  /// No description provided for @wtwStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Today it is {band}.'**
  String wtwStep1Body(String band);

  /// No description provided for @wtwStep2Name.
  ///
  /// In en, this message translates to:
  /// **'This clothing'**
  String get wtwStep2Name;

  /// No description provided for @wtwStep2Body.
  ///
  /// In en, this message translates to:
  /// **'This is the {garment}.'**
  String wtwStep2Body(String garment);

  /// No description provided for @wtwStep3Name.
  ///
  /// In en, this message translates to:
  /// **'What to do'**
  String get wtwStep3Name;

  /// No description provided for @wtwStep3Hot.
  ///
  /// In en, this message translates to:
  /// **'It is hot today. Choose something light and airy.'**
  String get wtwStep3Hot;

  /// No description provided for @wtwStep3Mild.
  ///
  /// In en, this message translates to:
  /// **'The weather is pleasant. This is fine to wear.'**
  String get wtwStep3Mild;

  /// No description provided for @wtwStep3Cool.
  ///
  /// In en, this message translates to:
  /// **'It is a little cool. Add something warm if you go out.'**
  String get wtwStep3Cool;

  /// No description provided for @wtwStep3Cold.
  ///
  /// In en, this message translates to:
  /// **'It is cold. Wear something thick and warm.'**
  String get wtwStep3Cold;

  /// No description provided for @cookWithMeTitle.
  ///
  /// In en, this message translates to:
  /// **'Cook with me'**
  String get cookWithMeTitle;

  /// No description provided for @recipeVaultEmpty.
  ///
  /// In en, this message translates to:
  /// **'No recipes yet'**
  String get recipeVaultEmpty;

  /// No description provided for @addRecipe.
  ///
  /// In en, this message translates to:
  /// **'Add a new recipe'**
  String get addRecipe;

  /// No description provided for @recipeStepsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} steps'**
  String recipeStepsCount(int count);

  /// No description provided for @answerFallback.
  ///
  /// In en, this message translates to:
  /// **'Let\'s look at this together.'**
  String get answerFallback;

  /// No description provided for @tmaStep1Name.
  ///
  /// In en, this message translates to:
  /// **'What is it?'**
  String get tmaStep1Name;

  /// No description provided for @tmaStep2Name.
  ///
  /// In en, this message translates to:
  /// **'Where is it from?'**
  String get tmaStep2Name;

  /// No description provided for @tmaStep3Name.
  ///
  /// In en, this message translates to:
  /// **'How do we use it?'**
  String get tmaStep3Name;

  /// No description provided for @itoStep1Name.
  ///
  /// In en, this message translates to:
  /// **'What this is'**
  String get itoStep1Name;

  /// No description provided for @itoStep2Name.
  ///
  /// In en, this message translates to:
  /// **'What I can see'**
  String get itoStep2Name;

  /// No description provided for @itoStep3Name.
  ///
  /// In en, this message translates to:
  /// **'What to do'**
  String get itoStep3Name;

  /// No description provided for @verdictFresh.
  ///
  /// In en, this message translates to:
  /// **'fresh'**
  String get verdictFresh;

  /// No description provided for @verdictRipe.
  ///
  /// In en, this message translates to:
  /// **'ripe'**
  String get verdictRipe;

  /// No description provided for @verdictSpoiled.
  ///
  /// In en, this message translates to:
  /// **'spoiled'**
  String get verdictSpoiled;

  /// No description provided for @verdictMismatched.
  ///
  /// In en, this message translates to:
  /// **'mismatched'**
  String get verdictMismatched;

  /// No description provided for @verdictFine.
  ///
  /// In en, this message translates to:
  /// **'fine'**
  String get verdictFine;

  /// No description provided for @verdictUnsure.
  ///
  /// In en, this message translates to:
  /// **'not sure'**
  String get verdictUnsure;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
