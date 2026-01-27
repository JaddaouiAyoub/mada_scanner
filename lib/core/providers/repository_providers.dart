import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:doc_scanner/features/documents/data/models/document_model.dart';
import 'package:doc_scanner/features/documents/data/repositories/document_repository_impl.dart';
import 'package:doc_scanner/features/documents/domain/repositories/document_repository.dart';
import 'package:doc_scanner/features/camera/data/repositories/edge_detection_repository_impl.dart';
import 'package:doc_scanner/features/camera/domain/repositories/edge_detection_repository.dart';
import 'package:doc_scanner/features/documents/domain/entities/document.dart';
import 'package:doc_scanner/features/documents/domain/repositories/pdf_repository.dart';
import 'package:doc_scanner/features/documents/data/repositories/pdf_repository_impl.dart';

// Box Providers
final documentBoxProvider = Provider<Box<DocumentModel>>((ref) {
  return Hive.box<DocumentModel>('documents');
});

// Repository Providers
final documentRepositoryProvider = Provider<DocumentRepository>((ref) {
  final box = ref.watch(documentBoxProvider);
  return DocumentRepositoryImpl(box);
});

final edgeDetectionRepositoryProvider = Provider<EdgeDetectionRepository>((
  ref,
) {
  return EdgeDetectionRepositoryImpl();
});

final pdfRepositoryProvider = Provider<PdfRepository>((ref) {
  return PdfRepositoryImpl();
});

// Data Stream Providers
final documentsStreamProvider = StreamProvider<List<Document>>((ref) async* {
  final box = ref.watch(documentBoxProvider);

  // Emit initial values immediately
  yield box.values.cast<Document>().toList();

  // Watch for changes and emit updated list
  await for (final _ in box.watch()) {
    yield box.values.cast<Document>().toList();
  }
});

final recentDocumentsProvider = Provider<List<Document>>((ref) {
  final docsAsync = ref.watch(documentsStreamProvider);
  return docsAsync.when(
    data: (docs) {
      final sorted = List<Document>.from(docs);
      sorted.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
      return sorted;
    },
    loading: () => [],
    error: (e, s) => [],
  );
});
