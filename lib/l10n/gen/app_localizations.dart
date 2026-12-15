import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Summary App'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Any material… made simple'**
  String get appTagline;

  /// No description provided for @tabSummarize.
  ///
  /// In en, this message translates to:
  /// **'Summarize'**
  String get tabSummarize;

  /// No description provided for @tabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get tabHistory;

  /// No description provided for @tabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// No description provided for @inputHint.
  ///
  /// In en, this message translates to:
  /// **'Paste text here… or open a file or capture a page'**
  String get inputHint;

  /// No description provided for @summarizeButton.
  ///
  /// In en, this message translates to:
  /// **'Summarize simply'**
  String get summarizeButton;

  /// No description provided for @clearButton.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearButton;

  /// No description provided for @openFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get openFile;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @words.
  ///
  /// In en, this message translates to:
  /// **'words'**
  String get words;

  /// No description provided for @textTruncated.
  ///
  /// In en, this message translates to:
  /// **'Text is too large — only the first 200,000 characters were loaded'**
  String get textTruncated;

  /// No description provided for @pointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Key points'**
  String get pointsTitle;

  /// No description provided for @explanationTitle.
  ///
  /// In en, this message translates to:
  /// **'Simple explanation'**
  String get explanationTitle;

  /// No description provided for @copySummary.
  ///
  /// In en, this message translates to:
  /// **'Copy summary'**
  String get copySummary;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied ✓'**
  String get copied;

  /// No description provided for @compressionLabel.
  ///
  /// In en, this message translates to:
  /// **'Compression'**
  String get compressionLabel;

  /// No description provided for @originalLabel.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get originalLabel;

  /// No description provided for @resultTitle.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get resultTitle;

  /// No description provided for @savedToHistory.
  ///
  /// In en, this message translates to:
  /// **'Saved to history ✓'**
  String get savedToHistory;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Summary is ready but was not saved to history'**
  String get saveFailed;

  /// No description provided for @lastSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Last summary from history'**
  String get lastSummaryTitle;

  /// No description provided for @removeFromHome.
  ///
  /// In en, this message translates to:
  /// **'Clear from home'**
  String get removeFromHome;

  /// No description provided for @inputTooShort.
  ///
  /// In en, this message translates to:
  /// **'The text is too short — at least 30 words are needed to summarize meaningfully.'**
  String get inputTooShort;

  /// No description provided for @invalidFile.
  ///
  /// In en, this message translates to:
  /// **'This is not a text or PDF file — binary files (Word/images/archives) are not supported offline.'**
  String get invalidFile;

  /// No description provided for @fileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is larger than 20 MB — try a smaller file.'**
  String get fileTooLarge;

  /// No description provided for @pdfOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the PDF — it may be corrupted or password-protected.'**
  String get pdfOpenFailed;

  /// No description provided for @pdfPagesLimited.
  ///
  /// In en, this message translates to:
  /// **'Only the first 50 pages were read for speed'**
  String get pdfPagesLimited;

  /// No description provided for @pdfCharLimited.
  ///
  /// In en, this message translates to:
  /// **'Only the first 200,000 characters are summarized for speed'**
  String get pdfCharLimited;

  /// No description provided for @scannedPdf.
  ///
  /// In en, this message translates to:
  /// **'This PDF is scanned (image pages) — there is no text to extract directly.'**
  String get scannedPdf;

  /// No description provided for @runOcr.
  ///
  /// In en, this message translates to:
  /// **'Run OCR on the pages'**
  String get runOcr;

  /// No description provided for @previewNote.
  ///
  /// In en, this message translates to:
  /// **'Preview of the first 2,000 characters — summarizing uses the full text.'**
  String get previewNote;

  /// No description provided for @filePickCancelled.
  ///
  /// In en, this message translates to:
  /// **'File selection cancelled.'**
  String get filePickCancelled;

  /// No description provided for @noTextFound.
  ///
  /// In en, this message translates to:
  /// **'No clear text found in the image — move closer, improve lighting, and try again.'**
  String get noTextFound;

  /// No description provided for @recognitionFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong reading the image — try again.'**
  String get recognitionFailed;

  /// No description provided for @cameraFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong with the camera — try again or open a file instead.'**
  String get cameraFailed;

  /// No description provided for @unexpected.
  ///
  /// In en, this message translates to:
  /// **'Something unexpected happened — try again.'**
  String get unexpected;

  /// No description provided for @emptyInput.
  ///
  /// In en, this message translates to:
  /// **'Type or paste some text first 🙂'**
  String get emptyInput;

  /// No description provided for @captureTitle.
  ///
  /// In en, this message translates to:
  /// **'Capture page'**
  String get captureTitle;

  /// No description provided for @captureButton.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get captureButton;

  /// No description provided for @cameraPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera permission denied — open system settings and allow it.'**
  String get cameraPermissionDenied;

  /// No description provided for @noCamera.
  ///
  /// In en, this message translates to:
  /// **'No camera available on this device — paste text or open a file instead.'**
  String get noCamera;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Summary history'**
  String get historyTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search history…'**
  String get searchHint;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No summaries yet — summarize your first text and it will be saved here.'**
  String get historyEmpty;

  /// No description provided for @noSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No results for this search.'**
  String get noSearchResults;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted ✓'**
  String get deleted;

  /// No description provided for @storageFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read or write the history — try again.'**
  String get storageFailed;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @clearAllConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete all saved summaries?'**
  String get clearAllConfirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, delete'**
  String get confirm;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @notFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get notFoundTitle;

  /// No description provided for @notFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This link does not exist in the app.'**
  String get notFoundMessage;

  /// No description provided for @ocrProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Reading the file pages'**
  String get ocrProgressLabel;

  /// No description provided for @extractingLabel.
  ///
  /// In en, this message translates to:
  /// **'Preparing the text'**
  String get extractingLabel;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get darkMode;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @lengthLabel.
  ///
  /// In en, this message translates to:
  /// **'Summary length'**
  String get lengthLabel;

  /// No description provided for @lengthShort.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get lengthShort;

  /// No description provided for @lengthMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get lengthMedium;

  /// No description provided for @lengthDetailed.
  ///
  /// In en, this message translates to:
  /// **'Detailed'**
  String get lengthDetailed;

  /// No description provided for @showInSource.
  ///
  /// In en, this message translates to:
  /// **'Show in source text'**
  String get showInSource;

  /// No description provided for @hideInSource.
  ///
  /// In en, this message translates to:
  /// **'Hide source text'**
  String get hideInSource;

  /// No description provided for @sourceHighlightNote.
  ///
  /// In en, this message translates to:
  /// **'The sentences the summary came from are highlighted'**
  String get sourceHighlightNote;

  /// No description provided for @sourcePreviewNote.
  ///
  /// In en, this message translates to:
  /// **'Preview of the first 4,000 characters of the source text'**
  String get sourcePreviewNote;

  /// No description provided for @reviewCards.
  ///
  /// In en, this message translates to:
  /// **'Review cards'**
  String get reviewCards;

  /// No description provided for @tapToReveal.
  ///
  /// In en, this message translates to:
  /// **'Tap to reveal the answer'**
  String get tapToReveal;

  /// No description provided for @questionLabel.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get questionLabel;

  /// No description provided for @answerLabel.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get answerLabel;

  /// No description provided for @nextCard.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextCard;

  /// No description provided for @previousCard.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previousCard;

  /// No description provided for @exportSummary.
  ///
  /// In en, this message translates to:
  /// **'Export as a text file'**
  String get exportSummary;

  /// No description provided for @exported.
  ///
  /// In en, this message translates to:
  /// **'File exported ✓'**
  String get exported;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not export the file — try again.'**
  String get exportFailed;

  /// No description provided for @searchInSummary.
  ///
  /// In en, this message translates to:
  /// **'Search in summary'**
  String get searchInSummary;

  /// No description provided for @searchInSummaryHint.
  ///
  /// In en, this message translates to:
  /// **'Type a word to search the summary…'**
  String get searchInSummaryHint;

  /// No description provided for @pin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get pin;

  /// No description provided for @unpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get unpin;

  /// No description provided for @addTag.
  ///
  /// In en, this message translates to:
  /// **'Add tag'**
  String get addTag;

  /// No description provided for @addTagHint.
  ///
  /// In en, this message translates to:
  /// **'Tag name…'**
  String get addTagHint;

  /// No description provided for @removeTag.
  ///
  /// In en, this message translates to:
  /// **'Remove tag'**
  String get removeTag;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @accessibility.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get accessibility;

  /// No description provided for @largeText.
  ///
  /// In en, this message translates to:
  /// **'Larger text'**
  String get largeText;

  /// No description provided for @highContrast.
  ///
  /// In en, this message translates to:
  /// **'Higher contrast'**
  String get highContrast;

  /// No description provided for @pdfExtracted.
  ///
  /// In en, this message translates to:
  /// **'Extracted {words} words from {pages, plural, =1{1 page} other{{pages} pages}}'**
  String pdfExtracted(int words, int pages);

  /// No description provided for @txtLoaded.
  ///
  /// In en, this message translates to:
  /// **'Text file loaded — {words} words'**
  String txtLoaded(int words);

  /// No description provided for @ocrExtracted.
  ///
  /// In en, this message translates to:
  /// **'Extracted {words} words via OCR from the file images'**
  String ocrExtracted(int words);

  /// No description provided for @cardCounter.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String cardCounter(int current, int total);

  /// No description provided for @matchesFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 match} other{{count} matches}}'**
  String matchesFound(int count);

  /// No description provided for @filesLoaded.
  ///
  /// In en, this message translates to:
  /// **'{files} files loaded together — {words} words'**
  String filesLoaded(int files, int words);

  /// No description provided for @someFilesSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count} skipped (scanned, unsupported or over the limit)'**
  String someFilesSkipped(int count);

  /// No description provided for @pickImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get pickImage;

  /// No description provided for @cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The camera is not working right now — try again or pick an image from the device.'**
  String get cameraUnavailable;

  /// No description provided for @readAloud.
  ///
  /// In en, this message translates to:
  /// **'Read aloud'**
  String get readAloud;

  /// No description provided for @stopReading.
  ///
  /// In en, this message translates to:
  /// **'Stop reading'**
  String get stopReading;

  /// No description provided for @shareSummary.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareSummary;

  /// No description provided for @voiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No voice for this language on your device.'**
  String get voiceUnavailable;

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open sharing — try again.'**
  String get shareFailed;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
