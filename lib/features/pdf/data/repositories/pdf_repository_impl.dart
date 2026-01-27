import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:doc_scanner/core/errors/exceptions.dart';
import 'package:doc_scanner/core/errors/result.dart';
import 'package:doc_scanner/features/pdf/domain/repositories/pdf_repository.dart';

class PdfRepositoryImpl implements PdfRepository {
  @override
  Future<Result<String>> generatePdf({
    required List<String> imagePaths,
    String? fileName,
  }) async {
    try {
      final pdf = pw.Document();

      for (final path in imagePaths) {
        final image = pw.MemoryImage(File(path).readAsBytesSync());

        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            build: (pw.Context context) {
              return pw.Center(child: pw.Image(image));
            },
          ),
        );
      }

      final outputName =
          fileName ?? 'scan_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final outputDir = await getTemporaryDirectory();
      final outputFile = File('${outputDir.path}/$outputName');

      await outputFile.writeAsBytes(await pdf.save());

      return Right(outputFile.path);
    } catch (e) {
      return Left(PdfGenerationException(e.toString()));
    }
  }

  @override
  Future<Result<void>> sharePdf(String pdfPath) async {
    try {
      // Create an XFile from the path for share_plus
      final xFile = XFile(pdfPath);
      await Share.shareXFiles([xFile], text: 'Shared via DocScanner');
      return const Right(null);
    } catch (e) {
      return Left(PdfGenerationException(e.toString()));
    }
  }

  @override
  Future<String> getTemporaryPdfPath(String fileName) async {
    final outputDir = await getTemporaryDirectory();
    return '${outputDir.path}/$fileName';
  }
}
