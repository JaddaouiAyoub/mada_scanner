import 'package:doc_scanner/features/documents/data/models/document_page_model.dart';
import 'package:doc_scanner/features/documents/domain/entities/document.dart';
import 'package:hive/hive.dart';

part 'document_model.g.dart';

@HiveType(typeId: 0)
class DocumentModel extends Document {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final List<DocumentPageModel> pages;
  @HiveField(3)
  final String folderId;
  @HiveField(4)
  final List<String> tags;
  @HiveField(5)
  final bool isFavorite;
  @HiveField(6)
  final DateTime createdAt;
  @HiveField(7)
  final DateTime modifiedAt;
  @HiveField(8)
  final String? pdfPath;

  const DocumentModel({
    required this.id,
    required this.name,
    required this.pages,
    required this.folderId,
    required this.tags,
    required this.isFavorite,
    required this.createdAt,
    required this.modifiedAt,
    this.pdfPath,
  }) : super(
         id: id,
         name: name,
         pages: pages,
         folderId: folderId,
         tags: tags,
         isFavorite: isFavorite,
         createdAt: createdAt,
         modifiedAt: modifiedAt,
         pdfPath: pdfPath,
       );

  factory DocumentModel.fromEntity(Document doc) {
    return DocumentModel(
      id: doc.id,
      name: doc.name,
      pages: doc.pages.map((p) => DocumentPageModel.fromEntity(p)).toList(),
      folderId: doc.folderId,
      tags: doc.tags,
      isFavorite: doc.isFavorite,
      createdAt: doc.createdAt,
      modifiedAt: doc.modifiedAt,
      pdfPath: doc.pdfPath,
    );
  }
}
