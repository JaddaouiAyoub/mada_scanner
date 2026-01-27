import 'package:doc_scanner/core/errors/result.dart';
import 'package:doc_scanner/features/documents/domain/entities/document.dart';

abstract class DocumentRepository {
  /// Save a new document
  Future<Result<void>> saveDocument(Document document);

  /// Get all documents
  Future<Result<List<Document>>> getDocuments();

  /// Get a document by ID
  Future<Result<Document?>> getDocumentById(String id);

  /// Update an existing document
  Future<Result<void>> updateDocument(Document document);

  /// Delete a document
  Future<Result<void>> deleteDocument(String id);

  /// Search documents by query
  Future<Result<List<Document>>> searchDocuments(String query);
}
