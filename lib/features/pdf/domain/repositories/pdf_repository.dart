import 'package:doc_scanner/core/errors/result.dart';

abstract class PdfRepository {
  /// Generate a PDF from a list of images/pages
  Future<Result<String>> generatePdf({
    required List<String> imagePaths,
    String? fileName,
  });

  /// Share a generated PDF file
  Future<Result<void>> sharePdf(String pdfPath);

  /// Get temporary path for PDF generation
  Future<String> getTemporaryPdfPath(String fileName);
}
