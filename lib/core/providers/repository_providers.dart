import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:doc_scanner/features/documents/data/repositories/document_repository_impl.dart';
import 'package:doc_scanner/features/documents/domain/repositories/document_repository.dart';
import 'package:doc_scanner/features/camera/data/repositories/edge_detection_repository_impl.dart';
import 'package:doc_scanner/features/camera/domain/repositories/edge_detection_repository.dart';
import 'package:doc_scanner/features/pdf/data/repositories/pdf_repository_impl.dart';
import 'package:doc_scanner/features/pdf/domain/repositories/pdf_repository.dart';

// Repository Providers
final documentRepositoryProvider = Provider<DocumentRepository>((ref) {
  return DocumentRepositoryImpl();
});

final edgeDetectionRepositoryProvider = Provider<EdgeDetectionRepository>((
  ref,
) {
  return EdgeDetectionRepositoryImpl();
});

final pdfRepositoryProvider = Provider<PdfRepository>((ref) {
  return PdfRepositoryImpl();
});
