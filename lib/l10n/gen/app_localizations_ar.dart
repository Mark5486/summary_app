// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'سامري اب';

  @override
  String get appTagline => 'أي منهج… ببساطة شديدة';

  @override
  String get tabSummarize => 'تلخيص';

  @override
  String get tabHistory => 'السجل';

  @override
  String get tabSettings => 'الإعدادات';

  @override
  String get inputHint => 'الصق النص هنا… أو افتح ملف أو صوّر صفحة';

  @override
  String get summarizeButton => 'لخّصه ببساطة';

  @override
  String get clearButton => 'مسح';

  @override
  String get openFile => 'ملف';

  @override
  String get camera => 'كاميرا';

  @override
  String get words => 'كلمة';

  @override
  String get textTruncated =>
      'النص كبير جدًا — اتحمّل أول 200 ألف حرف بس عشان السرعة';

  @override
  String get pointsTitle => 'أهم النقاط';

  @override
  String get explanationTitle => 'شرح مبسط';

  @override
  String get copySummary => 'نسخ الملخص';

  @override
  String get copied => 'تم النسخ ✓';

  @override
  String get compressionLabel => 'الاختصار';

  @override
  String get originalLabel => 'الأصل';

  @override
  String get resultTitle => 'النتيجة';

  @override
  String get savedToHistory => 'محفوظ في السجل ✓';

  @override
  String get saveFailed => 'الملخص جاهز بس مش اتحفظ في السجل';

  @override
  String get lastSummaryTitle => 'آخر ملخص من السجل';

  @override
  String get removeFromHome => 'مسح من الهوم';

  @override
  String get inputTooShort =>
      'النص قصير أوي — محتاج 30 كلمة على الأقل عشان ألخصه بمعنى.';

  @override
  String get invalidFile =>
      'الملف ده مش ملف نصي ولا PDF — الملفات الثنائية (Word/صور/ضغط) مش مدعومة أوفلاين.';

  @override
  String get fileTooLarge => 'الملف أكبر من 20 ميجا — جرّب ملف أصغر.';

  @override
  String get pdfOpenFailed =>
      'مقدرتش أفتح ملف الـ PDF — الملف ممكن يكون بايظ أو محمي بكلمة سر.';

  @override
  String get pdfPagesLimited => 'اتقرا أول 50 صفحة بس عشان السرعة';

  @override
  String get pdfCharLimited => 'اتلخص أول 200 ألف حرف بس عشان السرعة';

  @override
  String get scannedPdf =>
      'الملف ده PDF ممسوح ضوئيًا (صفحات صور) — مفيش نص جواه يتستخرج مباشرة.';

  @override
  String get runOcr => 'تشغيل OCR على صفحات الملف';

  @override
  String get previewNote =>
      'معاينة أول 2000 حرف بس — التلخيص هيتم على النص الكامل.';

  @override
  String get filePickCancelled => 'لغيت اختيار الملف.';

  @override
  String get noTextFound =>
      'مفيش نص واضح في الصورة — قرّب الكاميرا وحسّن الإضاءة وجرّب تاني.';

  @override
  String get recognitionFailed => 'حصلت مشكلة في قراءة الصورة — جرّب تاني.';

  @override
  String get cameraFailed =>
      'مشكلة في الكاميرا — جرّب تاني أو افتح ملف بدل التصوير.';

  @override
  String get unexpected => 'حصل حاجة غير متوقعة — جرّب تاني.';

  @override
  String get emptyInput => 'اكتب أو الصق نص الأول 🙂';

  @override
  String get captureTitle => 'صوّر الصفحة';

  @override
  String get captureButton => 'تصوير';

  @override
  String get cameraPermissionDenied =>
      'صلاحية الكاميرا مرفوضة — افتح إعدادات النظام واسمح بيها.';

  @override
  String get noCamera =>
      'مفيش كاميرا متاحة على الجهاز — الصق النص أو افتح ملف بدل التصوير.';

  @override
  String get historyTitle => 'سجل الملخصات';

  @override
  String get searchHint => 'ابحث في السجل…';

  @override
  String get historyEmpty => 'لسه مفيش ملخصات — لخّص أول نص ودّي هيتحفظ هنا.';

  @override
  String get noSearchResults => 'مفيش نتائج للبحث ده.';

  @override
  String get delete => 'حذف';

  @override
  String get deleted => 'اتحذف ✓';

  @override
  String get storageFailed =>
      'مشكلة في قراءة السجل أو الكتابة عليه — جرّب تاني.';

  @override
  String get clearAll => 'مسح الكل';

  @override
  String get clearAllConfirm => 'تمسح كل الملخصات المحفوظة؟';

  @override
  String get cancel => 'إلغاء';

  @override
  String get confirm => 'أيوه امسح';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get notFoundTitle => 'الصفحة مش موجودة';

  @override
  String get notFoundMessage => 'الرابط ده مش موجود في التطبيق.';

  @override
  String get ocrProgressLabel => 'جاري قراءة صفحات الملف';

  @override
  String get extractingLabel => 'جاري تجهيز النص';

  @override
  String get darkMode => 'الوضع الغامق';

  @override
  String get language => 'اللغة';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'الإنجليزية';

  @override
  String get lengthLabel => 'طول الملخص';

  @override
  String get lengthShort => 'قصير';

  @override
  String get lengthMedium => 'متوسط';

  @override
  String get lengthDetailed => 'مفصل';

  @override
  String get showInSource => 'إظهار في النص الأصلي';

  @override
  String get hideInSource => 'إخفاء النص الأصلي';

  @override
  String get sourceHighlightNote => 'الجمل اللي طلع منها الملخص متظللة في النص';

  @override
  String get sourcePreviewNote => 'معاينة أول 4000 حرف من النص الأصلي';

  @override
  String get reviewCards => 'كروت مراجعة';

  @override
  String get tapToReveal => 'اضغط عشان تشوف الإجابة';

  @override
  String get questionLabel => 'سؤال';

  @override
  String get answerLabel => 'إجابة';

  @override
  String get nextCard => 'التالي';

  @override
  String get previousCard => 'السابق';

  @override
  String get exportSummary => 'تصدير كملف نصي';

  @override
  String get exported => 'اتصدّر الملف ✓';

  @override
  String get exportFailed => 'مشكلة في تصدير الملف — جرّب تاني.';

  @override
  String get searchInSummary => 'بحث في الملخص';

  @override
  String get searchInSummaryHint => 'اكتب كلمة للبحث في الملخص…';

  @override
  String get pin => 'تثبيت';

  @override
  String get unpin => 'إلغاء التثبيت';

  @override
  String get addTag => 'إضافة وسم';

  @override
  String get addTagHint => 'اسم الوسم…';

  @override
  String get removeTag => 'حذف الوسم';

  @override
  String get add => 'إضافة';

  @override
  String get accessibility => 'إمكانية الوصول';

  @override
  String get largeText => 'خط أكبر';

  @override
  String get highContrast => 'تباين أعلى';

  @override
  String pdfExtracted(int words, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages صفحة',
      one: 'صفحة واحدة',
    );
    return 'تم استخراج $words كلمة من $_temp0';
  }

  @override
  String txtLoaded(int words) {
    return 'تم تحميل ملف نصي — $words كلمة';
  }

  @override
  String ocrExtracted(int words) {
    return 'تم استخراج $words كلمة بالـ OCR من صور الملف';
  }

  @override
  String cardCounter(int current, int total) {
    return '$current من $total';
  }

  @override
  String matchesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتيجة',
      zero: 'مفيش نتائج',
    );
    return '$_temp0';
  }

  @override
  String filesLoaded(int files, int words) {
    return 'اتحمّل $files ملفات مع بعض — $words كلمة';
  }

  @override
  String someFilesSkipped(int count) {
    return '$count ملف اتخطى (ممسوح ضوئيًا أو غير مدعوم أو زيادة عن الحد)';
  }

  @override
  String get pickImage => 'صورة';

  @override
  String get cameraUnavailable =>
      'الكاميرا مش شغالة دلوقتي — جرّب تاني أو اختار صورة من الجهاز.';

  @override
  String get readAloud => 'اقرا بصوت عالي';

  @override
  String get stopReading => 'وقف القراءة';

  @override
  String get shareSummary => 'شارك';

  @override
  String get voiceUnavailable => 'مفيش صوت للغة دي على جهازك.';

  @override
  String get shareFailed => 'مقدرتش أفتح المشاركة — جرّب تاني.';
}
