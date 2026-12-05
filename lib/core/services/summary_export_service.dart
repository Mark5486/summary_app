import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

abstract class SummaryExportService {
  Future<bool?> saveTextFile(String fileName, String text);
}

class SummaryExportServiceImpl implements SummaryExportService {
  const SummaryExportServiceImpl();

  @override
  Future<bool?> saveTextFile(String fileName, String text) async {
    final path = await FilePicker.platform.saveFile(
      dialogTitle: fileName,
      fileName: fileName,
      bytes: Uint8List.fromList(utf8.encode(text)),
    );

    if (kIsWeb) return true;

    return path == null ? null : true;
  }
}
