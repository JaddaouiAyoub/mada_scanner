import 'package:doc_scanner/core/errors/result.dart';

abstract class PdfRepository {
  Future<Result<String>> generatePdf(
    List<String> imagePaths,
    String outputFileName,
  );
  Future<Result<String>> sharePdf(String pdfPath);
}
