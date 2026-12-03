// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Summary App';

  @override
  String get appTagline => 'Any material… made simple';

  @override
  String get tabSummarize => 'Summarize';

  @override
  String get tabHistory => 'History';

  @override
  String get tabSettings => 'Settings';

  @override
  String get inputHint => 'Paste text here… or open a file or capture a page';

  @override
  String get summarizeButton => 'Summarize simply';

  @override
  String get clearButton => 'Clear';

  @override
  String get openFile => 'File';

  @override
  String get camera => 'Camera';

  @override
  String get words => 'words';

  @override
  String get textTruncated =>
      'Text is too large — only the first 200,000 characters were loaded';

  @override
  String get pointsTitle => 'Key points';

  @override
  String get explanationTitle => 'Simple explanation';

  @override
  String get copySummary => 'Copy summary';

  @override
  String get copied => 'Copied ✓';

  @override
  String get compressionLabel => 'Compression';

  @override
  String get originalLabel => 'Original';

  @override
  String get resultTitle => 'Result';

  @override
  String get savedToHistory => 'Saved to history ✓';

  @override
  String get saveFailed => 'Summary is ready but was not saved to history';

  @override
  String get lastSummaryTitle => 'Last summary from history';

  @override
  String get removeFromHome => 'Clear from home';

  @override
  String get inputTooShort =>
      'The text is too short — at least 30 words are needed to summarize meaningfully.';

  @override
  String get invalidFile =>
      'This is not a text or PDF file — binary files (Word/images/archives) are not supported offline.';

  @override
  String get fileTooLarge =>
      'The file is larger than 20 MB — try a smaller file.';

  @override
  String get pdfOpenFailed =>
      'Could not open the PDF — it may be corrupted or password-protected.';

  @override
  String get pdfPagesLimited => 'Only the first 50 pages were read for speed';

  @override
  String get pdfCharLimited =>
      'Only the first 200,000 characters are summarized for speed';

  @override
  String get scannedPdf =>
      'This PDF is scanned (image pages) — there is no text to extract directly.';

  @override
  String get runOcr => 'Run OCR on the pages';

  @override
  String get previewNote =>
      'Preview of the first 2,000 characters — summarizing uses the full text.';

  @override
  String get filePickCancelled => 'File selection cancelled.';

  @override
  String get noTextFound =>
      'No clear text found in the image — move closer, improve lighting, and try again.';

  @override
  String get recognitionFailed =>
      'Something went wrong reading the image — try again.';

  @override
  String get cameraFailed =>
      'Something went wrong with the camera — try again or open a file instead.';

  @override
  String get unexpected => 'Something unexpected happened — try again.';

  @override
  String get emptyInput => 'Type or paste some text first 🙂';

  @override
  String get captureTitle => 'Capture page';

  @override
  String get captureButton => 'Capture';

  @override
  String get cameraPermissionDenied =>
      'Camera permission denied — open system settings and allow it.';

  @override
  String get noCamera =>
      'No camera available on this device — paste text or open a file instead.';

  @override
  String get historyTitle => 'Summary history';

  @override
  String get searchHint => 'Search history…';

  @override
  String get historyEmpty =>
      'No summaries yet — summarize your first text and it will be saved here.';

  @override
  String get noSearchResults => 'No results for this search.';

  @override
  String get delete => 'Delete';

  @override
  String get deleted => 'Deleted ✓';

  @override
  String get storageFailed =>
      'Could not read or write the history — try again.';

  @override
  String get clearAll => 'Clear all';

  @override
  String get clearAllConfirm => 'Delete all saved summaries?';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Yes, delete';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get notFoundMessage => 'This link does not exist in the app.';

  @override
  String get ocrProgressLabel => 'Reading the file pages';

  @override
  String get extractingLabel => 'Preparing the text';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get language => 'Language';

  @override
  String get arabic => 'Arabic';

  @override
  String get english => 'English';

  @override
  String get lengthLabel => 'Summary length';

  @override
  String get lengthShort => 'Short';

  @override
  String get lengthMedium => 'Medium';

  @override
  String get lengthDetailed => 'Detailed';

  @override
  String get showInSource => 'Show in source text';

  @override
  String get hideInSource => 'Hide source text';

  @override
  String get sourceHighlightNote =>
      'The sentences the summary came from are highlighted';

  @override
  String get sourcePreviewNote =>
      'Preview of the first 4,000 characters of the source text';

  @override
  String get reviewCards => 'Review cards';

  @override
  String get tapToReveal => 'Tap to reveal the answer';

  @override
  String get questionLabel => 'Question';

  @override
  String get answerLabel => 'Answer';

  @override
  String get nextCard => 'Next';

  @override
  String get previousCard => 'Previous';

  @override
  String get exportSummary => 'Export as a text file';

  @override
  String get exported => 'File exported ✓';

  @override
  String get exportFailed => 'Could not export the file — try again.';

  @override
  String get searchInSummary => 'Search in summary';

  @override
  String get searchInSummaryHint => 'Type a word to search the summary…';

  @override
  String get pin => 'Pin';

  @override
  String get unpin => 'Unpin';

  @override
  String get addTag => 'Add tag';

  @override
  String get addTagHint => 'Tag name…';

  @override
  String get removeTag => 'Remove tag';

  @override
  String get add => 'Add';

  @override
  String get accessibility => 'Accessibility';

  @override
  String get largeText => 'Larger text';

  @override
  String get highContrast => 'Higher contrast';

  @override
  String pdfExtracted(int words, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages pages',
      one: '1 page',
    );
    return 'Extracted $words words from $_temp0';
  }

  @override
  String txtLoaded(int words) {
    return 'Text file loaded — $words words';
  }

  @override
  String ocrExtracted(int words) {
    return 'Extracted $words words via OCR from the file images';
  }

  @override
  String cardCounter(int current, int total) {
    return '$current of $total';
  }

  @override
  String matchesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matches',
      one: '1 match',
    );
    return '$_temp0';
  }

  @override
  String filesLoaded(int files, int words) {
    return '$files files loaded together — $words words';
  }

  @override
  String someFilesSkipped(int count) {
    return '$count skipped (scanned, unsupported or over the limit)';
  }

  @override
  String get pickImage => 'Image';

  @override
  String get cameraUnavailable =>
      'The camera is not working right now — try again or pick an image from the device.';

  @override
  String get readAloud => 'Read aloud';

  @override
  String get stopReading => 'Stop reading';

  @override
  String get shareSummary => 'Share';

  @override
  String get voiceUnavailable => 'No voice for this language on your device.';

  @override
  String get shareFailed => 'Could not open sharing — try again.';
}
