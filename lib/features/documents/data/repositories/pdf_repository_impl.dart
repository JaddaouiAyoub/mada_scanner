import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:dartz/dartz.dart';
import 'package:doc_scanner/core/errors/exceptions.dart';
import 'package:doc_scanner/core/errors/result.dart';
import 'package:doc_scanner/features/documents/domain/repositories/pdf_repository.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:doc_scanner/core/utils/path_utils.dart';
import 'package:image/image.dart' as img;

class PdfRepositoryImpl implements PdfRepository {
  @override
  Future<Result<String>> generatePdf(
    List<String> imagePaths,
    String outputFileName,
  ) async {
    debugPrint(
      "DEBUG: [PdfRepositoryImpl] generatePdf starting for ${imagePaths.length} images.",
    );
    try {
      final pdf = pw.Document();

      for (int i = 0; i < imagePaths.length; i++) {
        final imagePath = imagePaths[i];
        final normalizedPath = PathUtils.normalizePath(imagePath);
        debugPrint(
          "DEBUG: [PdfRepositoryImpl] Processing image $i: $normalizedPath",
        );

        final file = File(normalizedPath);
        if (!await file.exists()) {
          debugPrint(
            "DEBUG: [PdfRepositoryImpl] ERROR: File does not exist at $normalizedPath",
          );
          return Left(
            PdfGenerationException("Image file not found: $normalizedPath"),
          );
        }

        debugPrint("DEBUG: [PdfRepositoryImpl] Reading bytes for image $i...");
        final bytes = await file.readAsBytes();
        debugPrint(
          "DEBUG: [PdfRepositoryImpl] Read ${bytes.length} bytes for image $i.",
        );

        final image = pw.MemoryImage(bytes);

        // Decode image to get dimensions for dynamic page sizing
        final decodedImage = img.decodeImage(bytes);
        PdfPageFormat pageFormat = PdfPageFormat.a4.copyWith(
          marginTop: 0,
          marginBottom: 0,
          marginLeft: 0,
          marginRight: 0,
        );

        if (decodedImage != null) {
          final double imgWidth = decodedImage.width.toDouble();
          final double imgHeight = decodedImage.height.toDouble();
          final double aspectRatio = imgWidth / imgHeight;

          // Maintain A4 width but adjust height to match aspect ratio exactly
          pageFormat = PdfPageFormat(
            PdfPageFormat.a4.width,
            PdfPageFormat.a4.width / aspectRatio,
            marginAll: 0,
          );
        }

        debugPrint("DEBUG: [PdfRepositoryImpl] Adding page $i to PDF...");
        pdf.addPage(
          pw.Page(
            pageFormat: pageFormat,
            margin: const pw.EdgeInsets.all(0),
            build: (pw.Context context) {
              return pw.Image(image, fit: pw.BoxFit.fill);
            },
          ),
        );
      }

      debugPrint("DEBUG: [PdfRepositoryImpl] Saving PDF structure to bytes...");
      final pdfBytes = await pdf.save();
      debugPrint(
        "DEBUG: [PdfRepositoryImpl] PDF saved to memory. Size: ${pdfBytes.length} bytes.",
      );

      debugPrint(
        "DEBUG: [PdfRepositoryImpl] Writing PDF to file: $outputFileName",
      );
      final outputFile = File(outputFileName);
      await outputFile.writeAsBytes(pdfBytes);
      debugPrint(
        "DEBUG: [PdfRepositoryImpl] PDF written successfully to disk.",
      );

      return Right(outputFile.path);
    } catch (e) {
      debugPrint(
        "DEBUG: [PdfRepositoryImpl] EXCEPTION during PDF generation: $e",
      );
      return Left(PdfGenerationException(e.toString()));
    }
  }

  @override
  Future<Result<String>> sharePdf(String pdfPath) async {
    try {
      // Using printing package or share_plus
      await Printing.sharePdf(
        bytes: File(pdfPath).readAsBytesSync(),
        filename: pdfPath.split('/').last,
      );
      return Right(pdfPath);
    } catch (e) {
      return Left(PdfGenerationException(e.toString()));
    }
  }
}
