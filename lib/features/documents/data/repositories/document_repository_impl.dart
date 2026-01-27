import 'package:dartz/dartz.dart';
import 'package:doc_scanner/core/constants/app_constants.dart';
import 'package:doc_scanner/core/errors/exceptions.dart';
import 'package:doc_scanner/core/errors/result.dart';
import 'package:doc_scanner/features/documents/domain/entities/document.dart';
import 'package:doc_scanner/features/documents/domain/repositories/document_repository.dart';
import 'package:hive_flutter/hive_flutter.dart';

class DocumentRepositoryImpl implements DocumentRepository {
  final Box? _box; // Injected for testing, or opened internally

  DocumentRepositoryImpl([this._box]);

  Future<Box> get _documentBox async {
    if (_box != null) return _box;
    if (Hive.isBoxOpen(AppConstants.documentsBox)) {
      return Hive.box(AppConstants.documentsBox);
    }
    return await Hive.openBox(AppConstants.documentsBox);
  }

  @override
  Future<Result<void>> saveDocument(Document document) async {
    try {
      final box = await _documentBox;
      await box.put(document.id, document.toMap());
      return const Right(null);
    } catch (e) {
      return Left(StorageException(e.toString()));
    }
  }

  @override
  Future<Result<List<Document>>> getDocuments() async {
    try {
      final box = await _documentBox;
      final documents = box.values
          .map((e) {
            if (e is Map) {
              return Document.fromMap(Map<String, dynamic>.from(e));
            }
            return null; // Handle unexpected types
          })
          .whereType<Document>()
          .toList();

      // Sort by modifiedAt descending
      documents.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));

      return Right(documents);
    } catch (e) {
      return Left(StorageException(e.toString()));
    }
  }

  @override
  Future<Result<Document?>> getDocumentById(String id) async {
    // Implementation
    return const Right(null);
  }

  @override
  Future<Result<void>> updateDocument(Document document) async {
    // Implementation
    return const Right(null);
  }

  @override
  Future<Result<void>> deleteDocument(String id) async {
    // Implementation
    return const Right(null);
  }

  @override
  Future<Result<List<Document>>> searchDocuments(String query) async {
    // Implementation
    return const Right([]);
  }
}
