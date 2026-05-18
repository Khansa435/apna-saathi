// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appName => 'اپنا ساتھی';

  @override
  String get languagePickerTitle => 'زبان منتخب کرو';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageUrdu => 'اردو';

  @override
  String get continueLabel => 'آگے بڑھو';

  @override
  String get nameEntryTitle => 'ساتھی تمہیں کیا کہہ کر بلائے؟';

  @override
  String get nameEntryHint => 'تمہارا نام';

  @override
  String greeting(String name) {
    return 'السلام علیکم، $name';
  }

  @override
  String get tapAndSpeak => 'دباؤ اور بولو';

  @override
  String get learnTitle => 'سیکھو';

  @override
  String get learnSubtitle => 'اپنی صلاحیتیں بناؤ';

  @override
  String get doTitle => 'کرو';

  @override
  String get doSubtitle => 'ابھی مدد کرو';

  @override
  String get rememberTitle => 'یاد';

  @override
  String get rememberSubtitle => 'ساتھی تمہاری یاد رکھے';

  @override
  String get settingsTitle => 'ترتیبات';

  @override
  String get settingsLanguage => 'زبان';

  @override
  String get sayItAgain => 'دوبارہ کہو';

  @override
  String get comingSoon => 'جلد آ رہا ہے';

  @override
  String get tmaTitle => 'بتاؤ اس کے بارے میں';

  @override
  String get tmaEmptyTitle => 'دکھاؤ یا بتاؤ';

  @override
  String get tmaEmptyHint =>
      'تصویر لینے کے لیے کیمرہ دبائیں، یا سوال کرنے کے لیے مائیک دبائیں۔';

  @override
  String get tmaThinking => 'ساتھی سوچ رہا ہے…';

  @override
  String get tmaShow => 'دکھاؤ';

  @override
  String get tmaTell => 'بتاؤ';

  @override
  String get whatToWearTitle => 'کیا پہنوں؟';

  @override
  String get wtwWeatherQuestion => 'آج موسم کیسا ہے؟';

  @override
  String get bandHot => 'گرم';

  @override
  String get bandMild => 'معتدل';

  @override
  String get bandCool => 'ٹھنڈا';

  @override
  String get bandCold => 'سرد';

  @override
  String get wtwIdentifyButton => 'ساتھی کو کپڑا دکھاؤ';

  @override
  String get wtwGarmentTempHint => 'کپڑے کا نام لکھو — عارضی';

  @override
  String get wtwTellMe => 'بتاؤ';

  @override
  String get wtwStep1Name => 'آج کا موسم';

  @override
  String wtwStep1Body(String band) {
    return 'آج موسم $band ہے۔';
  }

  @override
  String get wtwStep2Name => 'یہ کپڑا';

  @override
  String wtwStep2Body(String garment) {
    return 'یہ $garment ہے۔';
  }

  @override
  String get wtwStep3Name => 'کیا کرو';

  @override
  String get wtwStep3Hot => 'آج گرمی ہے۔ ہلکا اور کھلا کپڑا پہنو۔';

  @override
  String get wtwStep3Mild => 'موسم خوشگوار ہے۔ یہ پہننا ٹھیک ہے۔';

  @override
  String get wtwStep3Cool => 'تھوڑی ٹھنڈ ہے۔ باہر جاؤ تو کچھ گرم پہن لو۔';

  @override
  String get wtwStep3Cold => 'سردی ہے۔ موٹا اور گرم کپڑا پہنو۔';

  @override
  String get cookWithMeTitle => 'آؤ پکائیں';

  @override
  String get recipeVaultEmpty => 'ابھی کوئی ترکیب نہیں';

  @override
  String get addRecipe => 'نئی ترکیب شامل کرو';

  @override
  String recipeStepsCount(int count) {
    return '$count مراحل';
  }

  @override
  String get answerFallback => 'آؤ اسے مل کر دیکھتے ہیں۔';

  @override
  String get tmaStep1Name => 'یہ کیا ہے؟';

  @override
  String get tmaStep2Name => 'یہ کہاں سے آتا ہے؟';

  @override
  String get tmaStep3Name => 'اسے کیسے استعمال کرتے ہیں؟';

  @override
  String get itoStep1Name => 'یہ کیا ہے';

  @override
  String get itoStep2Name => 'مجھے کیا نظر آتا ہے';

  @override
  String get itoStep3Name => 'کیا کرنا ہے';

  @override
  String get verdictFresh => 'تازہ';

  @override
  String get verdictRipe => 'پکا ہوا';

  @override
  String get verdictSpoiled => 'خراب';

  @override
  String get verdictMismatched => 'بے میل';

  @override
  String get verdictFine => 'ٹھیک';

  @override
  String get verdictUnsure => 'یقین نہیں';
}
