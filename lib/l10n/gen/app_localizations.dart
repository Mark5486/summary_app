import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  String get appName;

  String get appTagline;

  String get tabSummarize;

  String get tabHistory;

  String get tabSettings;

  String get inputHint;

  String get summarizeButton;

  String get clearButton;

  String get openFile;

  String get camera;

  String get words;

  String get textTruncated;

  String get pointsTitle;

  String get explanationTitle;

  String get copySummary;

  String get copied;

  String get compressionLabel;

  String get originalLabel;

  String get resultTitle;

  String get savedToHistory;

  String get saveFailed;

  String get lastSummaryTitle;

  String get removeFromHome;

  String get inputTooShort;

  String get invalidFile;

  String get fileTooLarge;

  String get pdfOpenFailed;

  String get pdfPagesLimited;

  String get pdfCharLimited;

  String get scannedPdf;

  String get runOcr;

  String get previewNote;

  String get filePickCancelled;

  String get noTextFound;

  String get recognitionFailed;

  String get cameraFailed;

  String get unexpected;

  String get emptyInput;

  String get captureTitle;

  String get captureButton;

  String get cameraPermissionDenied;

  String get noCamera;

  String get historyTitle;

  String get searchHint;

  String get historyEmpty;

  String get noSearchResults;

  String get delete;

  String get deleted;

  String get storageFailed;

  String get clearAll;

  String get clearAllConfirm;

  String get cancel;

  String get confirm;

  String get settingsTitle;

  String get notFoundTitle;

  String get notFoundMessage;

  String get ocrProgressLabel;

  String get extractingLabel;

  String get darkMode;

  String get language;

  String get arabic;

  String get english;

  String get lengthLabel;

  String get lengthShort;

  String get lengthMedium;

  String get lengthDetailed;

  String get showInSource;

  String get hideInSource;

  String get sourceHighlightNote;

  String get sourcePreviewNote;

  String get reviewCards;

  String get tapToReveal;

  String get questionLabel;

  String get answerLabel;

  String get nextCard;

  String get previousCard;

  String get exportSummary;

  String get exported;

  String get exportFailed;

  String get searchInSummary;

  String get searchInSummaryHint;

  String get pin;

  String get unpin;

  String get addTag;

  String get addTagHint;

  String get removeTag;

  String get add;

  String get accessibility;

  String get largeText;

  String get highContrast;

  String pdfExtracted(int words, int pages);

  String txtLoaded(int words);

  String ocrExtracted(int words);

  String cardCounter(int current, int total);

  String matchesFound(int count);

  String filesLoaded(int files, int words);

  String someFilesSkipped(int count);

  String get pickImage;

  String get cameraUnavailable;

  String get readAloud;

  String get stopReading;

  String get shareSummary;

  String get voiceUnavailable;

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
