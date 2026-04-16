// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'Prema Bhakti';

  @override
  String get templeName => 'परमहंस प्रेमा भक्ति धाम';

  @override
  String get templeNameLatin => 'Paramhans Prema Bhakti Dham';

  @override
  String get homeVisitorSearch => 'आगंतुक खोजें';

  @override
  String get homeDailyReport => 'दैनिक रिपोर्ट';

  @override
  String get homeBackupData => 'बैकअप और पुनर्स्थापना';

  @override
  String get searchHint => 'नाम, स्थान या मोबाइल से खोजें';

  @override
  String get addNewVisitor => 'नया आगंतुक जोड़ें';

  @override
  String get visitorDetail => 'आगंतुक विवरण';

  @override
  String get totalVisits => 'कुल भेंट';

  @override
  String get logVisit => 'भेंट दर्ज करें';

  @override
  String get incrementOne => 'त्वरित +1 भेंट';

  @override
  String get nameLabel => 'नाम';

  @override
  String get placeLabel => 'स्थान';

  @override
  String get mobileLabel => 'मोबाइल नंबर';

  @override
  String get optional => 'वैकल्पिक';

  @override
  String get adultMales => 'पुरुष (वैकल्पिक)';

  @override
  String get adultFemales => 'महिला (वैकल्पिक)';

  @override
  String get otherCountLabel => 'अन्य (संख्या)';

  @override
  String get visitDescriptionLabel => 'विवरण';

  @override
  String get save => 'सहेजें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get registerVisitor => 'आगंतुक पंजीकरण';

  @override
  String get reportTitle => 'दैनिक रिपोर्ट';

  @override
  String get selectDate => 'तारीख चुनें';

  @override
  String get totalHeadcount => 'कुल लोग (संख्या)';

  @override
  String get totalVisitEntries => 'भेंट प्रविष्टियाँ';

  @override
  String get noResults => 'कोई मेल खाता आगंतुक नहीं';

  @override
  String get visitTime => 'समय';

  @override
  String get errorNameRequired => 'नाम आवश्यक है';

  @override
  String get errorPlaceRequired => 'स्थान आवश्यक है';

  @override
  String get errorInvalidMobile =>
      'मान्य भारतीय मोबाइल दर्ज करें (10 अंक, या ASR के लिए 11, या 91 से शुरू 12), या खाली छोड़ें';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिंदी';

  @override
  String get language => 'भाषा';

  @override
  String get back => 'पीछे';

  @override
  String get systemLocale => 'सिस्टम डिफ़ॉल्ट';

  @override
  String get peopleThisVisit => 'लोग (यह भेंट)';

  @override
  String get saving => 'सहेजा जा रहा है…';

  @override
  String get savingRegisterHint =>
      'स्थानीय डेटाबेस में आगंतुक और पहली भेंट सहेजी जा रही है।';

  @override
  String get deleteVisitor => 'आगंतुक हटाएँ';

  @override
  String get deleteVisitorConfirm =>
      'इस आगंतुक और उनकी सभी भेंट प्रविष्टियाँ हटाएँ? यह पूर्ववत नहीं किया जा सकता।';

  @override
  String get delete => 'हटाएँ';

  @override
  String get visitorDeleted => 'आगंतुक हटा दिया गया';

  @override
  String get speakToFill => 'बोलकर भरें';

  @override
  String get listening => 'सुन रहा है…';

  @override
  String get stopListening => 'रोकें';

  @override
  String get speakCardTitle => 'बोलकर भरें';

  @override
  String get voiceOfflineNotice =>
      'आवाज़ माइक्रोफ़ोन से आती है। संख्या आपके फ़ोन पर समझी जाती है (हिंदी/अंग्रेज़ी)।';

  @override
  String get voiceGeminiNotice =>
      'वैकल्पिक: Gemini कुंजी होने पर पाठ ऑनलाइन भी भेजा जा सकता है।';

  @override
  String get geminiMissingKey =>
      'वैकल्पिक: बेहतर ऑनलाइन समझ के लिए GEMINI_API_KEY — बिना कुंजी भी ऑफ़लाइन नियम काम करते हैं।';

  @override
  String geminiError(Object error) {
    return 'वाक्य समझ नहीं आया: $error';
  }

  @override
  String get voiceOnlineNotice =>
      'आवाज़ माइक्रोफ़ोन से। डिवाइस पर पार्स होता है; GEMINI_API_KEY होने पर Gemini को भी पाठ जाता है।';

  @override
  String get dataBackupTitle => 'बैकअप और पुनर्स्थापना';

  @override
  String get exportBackup => 'डेटाबेस बैकअप निर्यात करें';

  @override
  String get restoreBackup => 'बैकअप फ़ाइल से पुनर्स्थापित करें';

  @override
  String get restoreConfirmTitle => 'सभी डेटा बदलें?';

  @override
  String get restoreConfirmBody =>
      'यह इस डिवाइस के सभी आगंतुक और भेंट को बैकअप फ़ाइल से बदल देगा। जारी रखें?';

  @override
  String get backupNotAvailableWeb =>
      'बैकअप और पुनर्स्थापना Android, iOS और डेस्कटॉप पर उपलब्ध है — वेब ब्राउज़र में नहीं।';

  @override
  String backupExportError(Object error) {
    return 'निर्यात विफल: $error';
  }

  @override
  String backupRestoreError(Object error) {
    return 'पुनर्स्थापना विफल: $error';
  }

  @override
  String get backupRestoreSuccess =>
      'डेटाबेस पुनर्स्थापित। सूची पुरानी लगे तो ऐप फिर से खोलें।';
}
