import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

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
    Locale('es'),
  ];

  /// No description provided for @subtitle.
  ///
  /// In en, this message translates to:
  /// **'Phase 0: Xiaomi test'**
  String get subtitle;

  /// No description provided for @deviceTitle.
  ///
  /// In en, this message translates to:
  /// **'1. This phone'**
  String get deviceTitle;

  /// No description provided for @deviceXiaomi.
  ///
  /// In en, this message translates to:
  /// **'Xiaomi phone detected. Whether it accepts local fonts is what this test finds out.'**
  String get deviceXiaomi;

  /// No description provided for @deviceOther.
  ///
  /// In en, this message translates to:
  /// **'This is not a Xiaomi phone. You can create the package, but not apply it here.'**
  String get deviceOther;

  /// No description provided for @deviceSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get deviceSystem;

  /// No description provided for @deviceRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get deviceRegion;

  /// No description provided for @deviceThemes.
  ///
  /// In en, this message translates to:
  /// **'Themes app'**
  String get deviceThemes;

  /// No description provided for @notFound.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get notFound;

  /// No description provided for @fontsTabHidden.
  ///
  /// In en, this message translates to:
  /// **'The Fonts tab may be hidden in this region. Some users report that it appears after changing the region to India or Indonesia. That also changes the store, currency and regional services. Only you can change it, in Settings.'**
  String get fontsTabHidden;

  /// No description provided for @fontTitle.
  ///
  /// In en, this message translates to:
  /// **'2. Font'**
  String get fontTitle;

  /// No description provided for @fontVariable.
  ///
  /// In en, this message translates to:
  /// **'variable'**
  String get fontVariable;

  /// No description provided for @fontStatic.
  ///
  /// In en, this message translates to:
  /// **'static'**
  String get fontStatic;

  /// No description provided for @fontPick.
  ///
  /// In en, this message translates to:
  /// **'Choose a TTF or OTF file'**
  String get fontPick;

  /// No description provided for @fontRights.
  ///
  /// In en, this message translates to:
  /// **'I have the right to use this font'**
  String get fontRights;

  /// No description provided for @fontNoLicense.
  ///
  /// In en, this message translates to:
  /// **'This file does not declare a license.'**
  String get fontNoLicense;

  /// No description provided for @includeLicense.
  ///
  /// In en, this message translates to:
  /// **'Include the license inside the package'**
  String get includeLicense;

  /// No description provided for @includeLicenseHint.
  ///
  /// In en, this message translates to:
  /// **'If Themes does not import the package, try again without it.'**
  String get includeLicenseHint;

  /// No description provided for @sampleText.
  ///
  /// In en, this message translates to:
  /// **'¿Qué tal, Íñigo? ¡El pingüino comió piña! 0123'**
  String get sampleText;

  /// No description provided for @createTitle.
  ///
  /// In en, this message translates to:
  /// **'3. Package'**
  String get createTitle;

  /// No description provided for @createButton.
  ///
  /// In en, this message translates to:
  /// **'Create and save to Downloads'**
  String get createButton;

  /// No description provided for @created.
  ///
  /// In en, this message translates to:
  /// **'Saved to Downloads: {name}'**
  String created(String name);

  /// No description provided for @applyTitle.
  ///
  /// In en, this message translates to:
  /// **'4. Apply it in Themes'**
  String get applyTitle;

  /// No description provided for @beforeApply.
  ///
  /// In en, this message translates to:
  /// **'To go back later: Themes > My account > Fonts > Local, open the default font (MiSans or Roboto) and tap Apply.'**
  String get beforeApply;

  /// No description provided for @step1.
  ///
  /// In en, this message translates to:
  /// **'Open Themes and go to My account.'**
  String get step1;

  /// No description provided for @step2.
  ///
  /// In en, this message translates to:
  /// **'Tap Themes, not Fonts. At the bottom, tap Import from SD card.'**
  String get step2;

  /// No description provided for @step3.
  ///
  /// In en, this message translates to:
  /// **'Open Downloads and choose {name}.'**
  String step3(String name);

  /// No description provided for @step4.
  ///
  /// In en, this message translates to:
  /// **'Go back to My account, then Fonts > Local. Open {title} at the end of the list.'**
  String step4(String title);

  /// No description provided for @step5.
  ///
  /// In en, this message translates to:
  /// **'Tap Apply and return here.'**
  String get step5;

  /// No description provided for @stepsNote.
  ///
  /// In en, this message translates to:
  /// **'Names may vary between versions of Themes.'**
  String get stepsNote;

  /// No description provided for @openThemes.
  ///
  /// In en, this message translates to:
  /// **'Open Themes'**
  String get openThemes;

  /// No description provided for @themesMissing.
  ///
  /// In en, this message translates to:
  /// **'The Themes app could not be opened on this phone.'**
  String get themesMissing;

  /// No description provided for @checkTitle.
  ///
  /// In en, this message translates to:
  /// **'5. Check'**
  String get checkTitle;

  /// No description provided for @checkButton.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get checkButton;

  /// No description provided for @stateApplied.
  ///
  /// In en, this message translates to:
  /// **'Detected as applied'**
  String get stateApplied;

  /// No description provided for @stateNotApplied.
  ///
  /// In en, this message translates to:
  /// **'Not detected'**
  String get stateNotApplied;

  /// No description provided for @stateReverted.
  ///
  /// In en, this message translates to:
  /// **'The font was reverted. You can apply it again from step 4.'**
  String get stateReverted;

  /// No description provided for @stateInconclusive.
  ///
  /// In en, this message translates to:
  /// **'Inconclusive: the system already looked like this font.'**
  String get stateInconclusive;

  /// No description provided for @askTester.
  ///
  /// In en, this message translates to:
  /// **'Now look at Settings. What do you see?'**
  String get askTester;

  /// No description provided for @answerApplied.
  ///
  /// In en, this message translates to:
  /// **'The new font'**
  String get answerApplied;

  /// No description provided for @answerNotApplied.
  ///
  /// In en, this message translates to:
  /// **'The usual font'**
  String get answerNotApplied;

  /// No description provided for @answerRejected.
  ///
  /// In en, this message translates to:
  /// **'Xiaomi rejected it (402)'**
  String get answerRejected;

  /// No description provided for @restartHint.
  ///
  /// In en, this message translates to:
  /// **'If Settings changed but it is not detected, close this app completely and open it again.'**
  String get restartHint;

  /// No description provided for @rejectedHelp.
  ///
  /// In en, this message translates to:
  /// **'Xiaomi\'s servers did not authorize the package. Try one thing at a time:\n• Turn off any VPN or proxy and switch between Wi-Fi and mobile data.\n• Sign out of the Xiaomi account in Themes, or sign in if you were not.\n• In Themes > Settings > Privacy, allow the device ID.\n• Clear the cache of Themes, import again and apply.'**
  String get rejectedHelp;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'6. Report'**
  String get reportTitle;

  /// No description provided for @reportNote.
  ///
  /// In en, this message translates to:
  /// **'Nothing is sent. Copy it and share it yourself. Repeat the check after 24 hours and after 7 days.'**
  String get reportNote;

  /// No description provided for @copyReport.
  ///
  /// In en, this message translates to:
  /// **'Copy report'**
  String get copyReport;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Report copied'**
  String get copied;

  /// No description provided for @errorDamaged.
  ///
  /// In en, this message translates to:
  /// **'The file is damaged or is not a TTF or OTF font.'**
  String get errorDamaged;

  /// No description provided for @errorCollection.
  ///
  /// In en, this message translates to:
  /// **'This is a TTC collection. Separate its fonts first.'**
  String get errorCollection;

  /// No description provided for @errorTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is over 50 MB.'**
  String get errorTooLarge;

  /// No description provided for @errorAndroid.
  ///
  /// In en, this message translates to:
  /// **'Saving to Downloads requires Android 10 or later.'**
  String get errorAndroid;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'It could not be completed: {detail}'**
  String errorGeneric(String detail);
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
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
