import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../cubit/summarize_state.dart';

class FileInfoCard extends StatelessWidget {
  final FileLoadInfo info;
  final VoidCallback? onRunOcr;
  final double? ocrProgress;
  final bool previewing;

  const FileInfoCard({
    super.key,
    required this.info,
    this.onRunOcr,
    this.ocrProgress,
    this.previewing = false,
  });

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);

    if (info.scanned) {
      return _card(
        context,
        color: Theme.of(context).colorScheme.tertiaryContainer,
        icon: Icons.image_search_outlined,
        title: s.scannedPdf,
        textColor: Theme.of(context).colorScheme.onTertiaryContainer,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (onRunOcr != null)
              FilledButton.icon(
                onPressed: onRunOcr,
                icon: const Icon(Icons.document_scanner_outlined),
                label: Text(s.runOcr),
              ),
            if (ocrProgress != null) ...[
              const SizedBox(height: AppSizes.paddingSmall),
              LinearProgressIndicator(
                value: ocrProgress!.clamp(0.0, 1.0),
                semanticsLabel: s.ocrProgressLabel,
              ),
            ],
          ],
        ),
      );
    }

    final String title;
    if (info.fileCount > 1) {
      title = s.filesLoaded(info.fileCount, info.wordCount);
    } else if (info.fromOcr) {
      title = s.ocrExtracted(info.wordCount);
    } else if (info.isPdf) {
      title = s.pdfExtracted(info.wordCount, info.pageCount ?? 1);
    } else {
      title = s.txtLoaded(info.wordCount);
    }

    final notes = <String>[
      if (info.skippedCount > 0) s.someFilesSkipped(info.skippedCount),
      if (info.pageLimitReached) s.pdfPagesLimited,
      if (info.charLimitReached) s.pdfCharLimited,
      if (previewing) s.previewNote,
    ];

    final IconData icon;
    if (info.fileCount > 1) {
      icon = Icons.library_books_outlined;
    } else if (info.isPdf) {
      icon = Icons.picture_as_pdf_outlined;
    } else if (info.fromOcr) {
      icon = Icons.photo_camera_outlined;
    } else {
      icon = Icons.description_outlined;
    }

    return _card(
      context,
      color: Theme.of(context).colorScheme.primaryContainer,
      icon: icon,
      title: title,
      child: notes.isEmpty
          ? null
          : Text(notes.join(' • '), style: AppTextStyles.hint(context)),
    );
  }

  Widget _card(
    BuildContext context, {
    required Color color,
    required IconData icon,
    required String title,
    Color? textColor,
    Widget? child,
  }) {
    return Card(
      color: color,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingMedium),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon),
            const SizedBox(width: AppSizes.paddingSmall),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.body(
                      context,
                    ).copyWith(color: textColor),
                  ),
                  if (child != null) ...[
                    const SizedBox(height: AppSizes.paddingSmall),
                    child,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
