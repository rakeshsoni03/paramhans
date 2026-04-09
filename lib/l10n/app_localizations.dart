import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('hi')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Temple Visitors'**
  String get appTitle;

  /// No description provided for @templeName.
  ///
  /// In en, this message translates to:
  /// **'परमहंस प्रेमा भक्ति धाम'**
  String get templeName;

  /// No description provided for @templeNameLatin.
  ///
  /// In en, this message translates to:
  /// **'Paramhans Prema Bhakti Dham'**
  String get templeNameLatin;

  /// No description provided for @homeVisitorSearch.
  ///
  /// In en, this message translates to:
  /// **'Visitor search'**
  String get homeVisitorSearch;

  /// No description provided for @homeDailyReport.
  ///
  /// In en, this message translates to:
  /// **'Daily report'**
  String get homeDailyReport;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name, place, or mobile'**
  String get searchHint;

  /// No description provided for @addNewVisitor.
  ///
  /// In en, this message translates to:
  /// **'Add new visitor'**
  String get addNewVisitor;

  /// No description provided for @visitorDetail.
  ///
  /// In en, this message translates to:
  /// **'Visitor details'**
  String get visitorDetail;

  /// No description provided for @totalVisits.
  ///
  /// In en, this message translates to:
  /// **'Total visits'**
  String get totalVisits;

  /// No description provided for @logVisit.
  ///
  /// In en, this message translates to:
  /// **'Log visit'**
  String get logVisit;

  /// No description provided for @incrementOne.
  ///
  /// In en, this message translates to:
  /// **'Quick +1 visit'**
  String get incrementOne;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @placeLabel.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get placeLabel;

  /// No description provided for @mobileLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileLabel;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'optional'**
  String get optional;

  /// No description provided for @adultMales.
  ///
  /// In en, this message translates to:
  /// **'Adult males'**
  String get adultMales;

  /// No description provided for @adultFemales.
  ///
  /// In en, this message translates to:
  /// **'Adult females'**
  String get adultFemales;

  /// No description provided for @childBoys.
  ///
  /// In en, this message translates to:
  /// **'Children (boys)'**
  String get childBoys;

  /// No description provided for @childGirls.
  ///
  /// In en, this message translates to:
  /// **'Children (girls)'**
  String get childGirls;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @registerVisitor.
  ///
  /// In en, this message translates to:
  /// **'Register visitor'**
  String get registerVisitor;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily report'**
  String get reportTitle;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @totalHeadcount.
  ///
  /// In en, this message translates to:
  /// **'Total people (headcount)'**
  String get totalHeadcount;

  /// No description provided for @totalVisitEntries.
  ///
  /// In en, this message translates to:
  /// **'Visit entries'**
  String get totalVisitEntries;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No matching visitors'**
  String get noResults;

  /// No description provided for @visitTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get visitTime;

  /// No description provided for @errorNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get errorNameRequired;

  /// No description provided for @errorPlaceRequired.
  ///
  /// In en, this message translates to:
  /// **'Place is required'**
  String get errorPlaceRequired;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'हिंदी'**
  String get languageHindi;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @systemLocale.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get systemLocale;

  /// No description provided for @peopleThisVisit.
  ///
  /// In en, this message translates to:
  /// **'People (this visit)'**
  String get peopleThisVisit;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @savingRegisterHint.
  ///
  /// In en, this message translates to:
  /// **'Writing visitor and first visit to the local database.'**
  String get savingRegisterHint;

  /// No description provided for @deleteVisitor.
  ///
  /// In en, this message translates to:
  /// **'Delete visitor'**
  String get deleteVisitor;

  /// No description provided for @deleteVisitorConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this visitor and all their visit entries? This cannot be undone.'**
  String get deleteVisitorConfirm;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @visitorDeleted.
  ///
  /// In en, this message translates to:
  /// **'Visitor deleted'**
  String get visitorDeleted;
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
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
