import 'package:doc_scanner/features/documents/domain/entities/document_page.dart';
import 'package:hive/hive.dart';

part 'document_page_model.g.dart';

@HiveType(typeId: 1)
class DocumentPageModel extends DocumentPage {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String imagePath;
  @HiveField(2)
  final String? filterType;
  @HiveField(3)
  final int order;
  @HiveField(4)
  final String? ocrText;
  @HiveField(5)
  final DateTime createdAt;

  const DocumentPageModel({
    required this.id,
    required this.imagePath,
    this.filterType,
    required this.order,
    this.ocrText,
    required this.createdAt,
  }) : super(
         id: id,
         imagePath: imagePath,
         filterType: filterType,
         order: order,
         ocrText: ocrText,
         createdAt: createdAt,
       );

  factory DocumentPageModel.fromEntity(DocumentPage page) {
    return DocumentPageModel(
      id: page.id,
      imagePath: page.imagePath,
      filterType: page.filterType,
      order: page.order,
      ocrText: page.ocrText,
      createdAt: page.createdAt,
    );
  }
}
