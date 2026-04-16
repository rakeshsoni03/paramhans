// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Prema Bhakti';

  @override
  String get templeName => 'परमहंस प्रेमा भक्ति धाम';

  @override
  String get templeNameLatin => 'Paramhans Prema Bhakti Dham';

  @override
  String get homeVisitorSearch => 'Visitor search';

  @override
  String get homeDailyReport => 'Daily report';

  @override
  String get homeBackupData => 'Backup & restore';

  @override
  String get searchHint => 'Search by name, place, or mobile';

  @override
  String get addNewVisitor => 'Add new visitor';

  @override
  String get visitorDetail => 'Visitor details';

  @override
  String get totalVisits => 'Total visits';

  @override
  String get logVisit => 'Log visit';

  @override
  String get incrementOne => 'Quick +1 visit';

  @override
  String get nameLabel => 'Name';

  @override
  String get placeLabel => 'Place';

  @override
  String get mobileLabel => 'Mobile number';

  @override
  String get optional => 'optional';

  @override
  String get adultMales => 'Male (optional)';

  @override
  String get adultFemales => 'Female (optional)';

  @override
  String get otherCountLabel => 'Other (count)';

  @override
  String get visitDescriptionLabel => 'Description';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get registerVisitor => 'Register visitor';

  @override
  String get reportTitle => 'Daily report';

  @override
  String get selectDate => 'Select date';

  @override
  String get totalHeadcount => 'Total people (headcount)';

  @override
  String get totalVisitEntries => 'Visit entries';

  @override
  String get noResults => 'No matching visitors';

  @override
  String get visitTime => 'Time';

  @override
  String get errorNameRequired => 'Name is required';

  @override
  String get errorPlaceRequired => 'Place is required';

  @override
  String get errorInvalidMobile =>
      'Enter a valid Indian mobile (10 digits, or 11 if recognition added an extra digit, or 12 starting with 91), or leave blank';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिंदी';

  @override
  String get language => 'Language';

  @override
  String get back => 'Back';

  @override
  String get systemLocale => 'System default';

  @override
  String get peopleThisVisit => 'People (this visit)';

  @override
  String get saving => 'Saving…';

  @override
  String get savingRegisterHint =>
      'Writing visitor and first visit to the local database.';

  @override
  String get deleteVisitor => 'Delete visitor';

  @override
  String get deleteVisitorConfirm =>
      'Delete this visitor and all their visit entries? This cannot be undone.';

  @override
  String get delete => 'Delete';

  @override
  String get visitorDeleted => 'Visitor deleted';

  @override
  String get speakToFill => 'Speak to fill';

  @override
  String get listening => 'Listening…';

  @override
  String get stopListening => 'Stop';

  @override
  String get speakCardTitle => 'Speak to fill';

  @override
  String get voiceOfflineNotice =>
      'Voice uses your microphone. Counts are parsed on your device (Hindi/English keywords).';

  @override
  String get voiceGeminiNotice =>
      'Optional: with a Gemini API key, text is also sent online for smarter parsing.';

  @override
  String get geminiMissingKey =>
      'Optional: add GEMINI_API_KEY for online parsing — offline rules still work without it.';

  @override
  String geminiError(Object error) {
    return 'Could not parse speech: $error';
  }

  @override
  String get voiceOnlineNotice =>
      'Voice uses your microphone. Offline parsing runs on device; with GEMINI_API_KEY, text is also sent to Google Gemini.';

  @override
  String get dataBackupTitle => 'Backup & restore';

  @override
  String get exportBackup => 'Export database backup';

  @override
  String get restoreBackup => 'Restore from backup file';

  @override
  String get restoreConfirmTitle => 'Replace all data?';

  @override
  String get restoreConfirmBody =>
      'This will replace all visitors and visits on this device with the backup file. Continue?';

  @override
  String get backupNotAvailableWeb =>
      'Backup and restore are available on Android, iOS, and desktop — not in the web browser.';

  @override
  String backupExportError(Object error) {
    return 'Export failed: $error';
  }

  @override
  String backupRestoreError(Object error) {
    return 'Restore failed: $error';
  }

  @override
  String get backupRestoreSuccess =>
      'Database restored. Restart the app if the list looks outdated.';
}
