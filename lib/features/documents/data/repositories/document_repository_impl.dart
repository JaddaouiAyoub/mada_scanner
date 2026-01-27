import 'package:flutter/foundation.dart';
import 'package:dartz/dartz.dart';
import 'package:doc_scanner/core/errors/exceptions.dart';
import 'package:doc_scanner/core/errors/result.dart';
import 'package:doc_scanner/features/documents/data/models/document_model.dart';
import 'package:doc_scanner/features/documents/domain/entities/document.dart';
import 'package:doc_scanner/features/documents/domain/repositories/document_repository.dart';
import 'package:hive_flutter/hive_flutter.dart';

class DocumentRepositoryImpl implements DocumentRepository {
  final Box<DocumentModel> _documentBox;

  DocumentRepositoryImpl(this._documentBox);

  @override
  Future<Result<void>> saveDocument(Document document) async {
    debugPrint(
      "DEBUG: [DocumentRepositoryImpl] saveDocument starting for ID: ${document.id}",
    );
    try {
      final model = DocumentModel.fromEntity(document);
      debugPrint(
        "DEBUG: [DocumentRepositoryImpl] Putting model into Hive box...",
      );
      await _documentBox.put(model.id, model);
      debugPrint("DEBUG: [DocumentRepositoryImpl] Hive put successful.");
      return const Right(null);
    } catch (e) {
      debugPrint(
        "DEBUG: [DocumentRepositoryImpl] EXCEPTION during Hive save: $e",
      );
      return Left(StorageException(e.toString()));
    }
  }

  @override
  Future<Result<List<Document>>> getDocuments() async {
    try {
      final documents = _documentBox.values.toList();
      // Sort by modifiedAt descending
      documents.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
      return Right(documents);
    } catch (e) {
      return Left(StorageException(e.toString()));
    }
  }

  @override
  Future<Result<Document?>> getDocumentById(String id) async {
    try {
      final document = _documentBox.get(id);
      return Right(document);
    } catch (e) {
      return Left(StorageException(e.toString()));
    }
  }

  @override
  Future<Result<void>> updateDocument(Document document) async {
    try {
      final model = DocumentModel.fromEntity(document);
      await _documentBox.put(model.id, model);
      return const Right(null);
    } catch (e) {
      return Left(StorageException(e.toString()));
    }
  }

  @override
  Future<Result<void>> deleteDocument(String id) async {
    try {
      await _documentBox.delete(id);
      return const Right(null);
    } catch (e) {
      return Left(StorageException(e.toString()));
    }
  }

  @override
  Future<Result<List<Document>>> searchDocuments(String query) async {
    try {
      final documents = _documentBox.values.where((doc) {
        final titleMatch = doc.name.toLowerCase().contains(query.toLowerCase());
        final tagMatch = doc.tags.any(
          (tag) => tag.toLowerCase().contains(query.toLowerCase()),
        );
        return titleMatch || tagMatch;
      }).toList();
      // Sort by modifiedAt descending
      documents.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
      return Right(documents);
    } catch (e) {
      return Left(StorageException(e.toString()));
    }
  }
}
