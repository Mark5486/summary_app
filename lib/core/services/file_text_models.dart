part of 'file_text_service.dart';

class FileLoadResult {
  final String text;

  final bool isPdf;

  final Uint8List? pdfBytes;

  final int? pageCount;

  final bool pageLimitReached;

  final bool charLimitReached;

  final bool scanned;

  final int wordCount;

  final List<String> fileNames;

  final int skippedFiles;

  const FileLoadResult({
    required this.text,
    required this.isPdf,
    required this.wordCount,
    this.pdfBytes,
    this.pageCount,
    this.pageLimitReached = false,
    this.charLimitReached = false,
    this.scanned = false,
    this.fileNames = const [],
    this.skippedFiles = 0,
  });
}

class LoadedFilePart {
  final String name;

  final String text;

  final bool isPdf;

  final int wordCount;

  final bool charLimitReached;

  final bool pageLimitReached;

  const LoadedFilePart({
    required this.name,
    required this.text,
    required this.isPdf,
    required this.wordCount,
    this.charLimitReached = false,
    this.pageLimitReached = false,
  });
}
