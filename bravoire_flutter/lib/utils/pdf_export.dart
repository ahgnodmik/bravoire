import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../l10n/app_strings.dart';
import '../models/bravo_note.dart';

Future<Uint8List> buildNotesPdf({
  required List<BravoNote> notes,
  required AppStrings strings,
}) async {
  final font = await fontFromAssetBundle('assets/fonts/NotoSansKR-Regular.ttf');
  final boldFont = await fontFromAssetBundle(
    'assets/fonts/NotoSansKR-Bold.ttf',
  );
  final emojiFont = await fontFromAssetBundle(
    'assets/fonts/NotoColorEmoji.ttf',
  );
  final dateFormat = DateFormat('yyyy.MM.dd HH:mm');
  final sortedNotes = [...notes]
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  final theme = pw.ThemeData.withFont(
    base: font,
    bold: boldFont,
    fontFallback: [emojiFont],
  );

  final pdf = pw.Document(title: strings.pdfDocumentTitle, theme: theme);

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(32, 36, 32, 36),
      header:
          (context) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                strings.pdfDocumentTitle,
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blueGrey900,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                '${strings.pdfGeneratedAt}: ${dateFormat.format(DateTime.now())}',
                style: const pw.TextStyle(
                  fontSize: 9,
                  color: PdfColors.blueGrey500,
                ),
              ),
              pw.Divider(color: PdfColors.blueGrey100),
            ],
          ),
      footer:
          (context) => pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              '${context.pageNumber} / ${context.pagesCount}',
              style: const pw.TextStyle(
                fontSize: 9,
                color: PdfColors.blueGrey400,
              ),
            ),
          ),
      build:
          (context) => [
            for (final note in sortedNotes)
              _buildNoteBlock(note, strings, dateFormat),
          ],
    ),
  );

  return pdf.save();
}

pw.Widget _buildNoteBlock(
  BravoNote note,
  AppStrings strings,
  DateFormat dateFormat,
) {
  final meta = [
    '${strings.pdfDateLabel}: ${dateFormat.format(note.createdAt)}',
    '${strings.pdfCategoryLabel}: ${strings.categoryName(note.category)}',
    '${strings.pdfFolderLabel}: ${strings.folderName(note.folder)}',
    if (note.emotionRating != null)
      '${strings.pdfEmotionLabel}: ${note.emotionRating!.emoji}',
    if (note.tags.isNotEmpty)
      '${strings.pdfTagsLabel}: ${note.tags.join(', ')}',
  ].join('  |  ');

  return pw.Container(
    margin: const pw.EdgeInsets.only(bottom: 14),
    padding: const pw.EdgeInsets.all(14),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: PdfColors.blueGrey100),
      borderRadius: pw.BorderRadius.circular(8),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          note.title,
          style: pw.TextStyle(
            fontSize: 14,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.blueGrey900,
          ),
        ),
        pw.SizedBox(height: 6),
        pw.Text(
          meta,
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.blueGrey500),
        ),
        pw.SizedBox(height: 10),
        pw.Text(
          note.content,
          style: const pw.TextStyle(
            fontSize: 11,
            color: PdfColors.blueGrey800,
            lineSpacing: 3,
          ),
        ),
      ],
    ),
  );
}
