// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get subtitle => 'Phase 0: Xiaomi test';

  @override
  String get deviceTitle => '1. This phone';

  @override
  String get deviceXiaomi =>
      'Xiaomi phone detected. Whether it accepts local fonts is what this test finds out.';

  @override
  String get deviceOther =>
      'This is not a Xiaomi phone. You can create the package, but not apply it here.';

  @override
  String get deviceSystem => 'System';

  @override
  String get deviceRegion => 'Region';

  @override
  String get deviceThemes => 'Themes app';

  @override
  String get notFound => 'Not found';

  @override
  String get fontsTabHidden =>
      'The Fonts tab may be hidden in this region. Some users report that it appears after changing the region to India or Indonesia. That also changes the store, currency and regional services. Only you can change it, in Settings.';

  @override
  String get fontTitle => '2. Font';

  @override
  String get fontVariable => 'variable';

  @override
  String get fontStatic => 'static';

  @override
  String get fontPick => 'Choose a TTF or OTF file';

  @override
  String get fontRights => 'I have the right to use this font';

  @override
  String get fontNoLicense => 'This file does not declare a license.';

  @override
  String get includeLicense => 'Include the license inside the package';

  @override
  String get includeLicenseHint =>
      'If Themes does not import the package, try again without it.';

  @override
  String get sampleText => '¿Qué tal, Íñigo? ¡El pingüino comió piña! 0123';

  @override
  String get createTitle => '3. Package';

  @override
  String get createButton => 'Create and save to Downloads';

  @override
  String created(String name) {
    return 'Saved to Downloads: $name';
  }

  @override
  String get applyTitle => '4. Apply it in Themes';

  @override
  String get beforeApply =>
      'To go back later: Themes > My account > Fonts > Local, open the default font (MiSans or Roboto) and tap Apply.';

  @override
  String get step1 => 'Open Themes and go to My account.';

  @override
  String get step2 =>
      'Tap Themes, not Fonts. At the bottom, tap Import from SD card.';

  @override
  String step3(String name) {
    return 'Open Downloads and choose $name.';
  }

  @override
  String step4(String title) {
    return 'Go back to My account, then Fonts > Local. Open $title at the end of the list.';
  }

  @override
  String get step5 => 'Tap Apply and return here.';

  @override
  String get stepsNote => 'Names may vary between versions of Themes.';

  @override
  String get openThemes => 'Open Themes';

  @override
  String get themesMissing =>
      'The Themes app could not be opened on this phone.';

  @override
  String get checkTitle => '5. Check';

  @override
  String get checkButton => 'Check again';

  @override
  String get stateApplied => 'Detected as applied';

  @override
  String get stateNotApplied => 'Not detected';

  @override
  String get stateReverted =>
      'The font was reverted. You can apply it again from step 4.';

  @override
  String get stateInconclusive =>
      'Inconclusive: the system already looked like this font.';

  @override
  String get askTester => 'Now look at Settings. What do you see?';

  @override
  String get answerApplied => 'The new font';

  @override
  String get answerNotApplied => 'The usual font';

  @override
  String get answerRejected => 'Xiaomi rejected it (402)';

  @override
  String get restartHint =>
      'If Settings changed but it is not detected, close this app completely and open it again.';

  @override
  String get rejectedHelp =>
      'Xiaomi\'s servers did not authorize the package. Try one thing at a time:\n• Turn off any VPN or proxy and switch between Wi-Fi and mobile data.\n• Sign out of the Xiaomi account in Themes, or sign in if you were not.\n• In Themes > Settings > Privacy, allow the device ID.\n• Clear the cache of Themes, import again and apply.';

  @override
  String get reportTitle => '6. Report';

  @override
  String get reportNote =>
      'Nothing is sent. Copy it and share it yourself. Repeat the check after 24 hours and after 7 days.';

  @override
  String get copyReport => 'Copy report';

  @override
  String get copied => 'Report copied';

  @override
  String get errorDamaged => 'The file is damaged or is not a TTF or OTF font.';

  @override
  String get errorCollection =>
      'This is a TTC collection. Separate its fonts first.';

  @override
  String get errorTooLarge => 'The file is over 50 MB.';

  @override
  String get errorAndroid =>
      'Saving to Downloads requires Android 10 or later.';

  @override
  String errorGeneric(String detail) {
    return 'It could not be completed: $detail';
  }
}
