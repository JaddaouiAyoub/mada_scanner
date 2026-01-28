import 'package:equatable/equatable.dart';
import 'document_page.dart';

/// Entity representing a complete document with multiple pages
class Document extends Equatable {
  final String id;
  final String name;
  final List<DocumentPage> pages;
  final String folderId;
  final List<String> tags;
  final bool isFavorite;
  final DateTime createdAt;
  final DateTime modifiedAt;
  final String? pdfPath;

  const Document({
    required this.id,
    required this.name,
    required this.pages,
    required this.folderId,
    this.tags = const [],
    this.isFavorite = false,
    required this.createdAt,
    required this.modifiedAt,
    this.pdfPath,
  });

  Document copyWith({
    String? id,
    String? name,
    List<DocumentPage>? pages,
    String? folderId,
    List<String>? tags,
    bool? isFavorite,
    DateTime? createdAt,
    DateTime? modifiedAt,
    String? pdfPath,
  }) {
    return Document(
      id: id ?? this.id,
      name: name ?? this.name,
      pages: pages ?? this.pages,
      folderId: folderId ?? this.folderId,
      tags: tags ?? this.tags,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      pdfPath: pdfPath ?? this.pdfPath,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'pages': pages.map((x) => x.toMap()).toList(),
      'folderId': folderId,
      'tags': tags,
      'isFavorite': isFavorite,
      'createdAt': createdAt.toIso8601String(),
      'modifiedAt': modifiedAt.toIso8601String(),
      'pdfPath': pdfPath,
    };
  }

  factory Document.fromMap(Map<String, dynamic> map) {
    return Document(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      pages: List<DocumentPage>.from(
        (map['pages'] as List<dynamic>).map<DocumentPage>(
          (x) => DocumentPage.fromMap(x as Map<String, dynamic>),
        ),
      ),
      folderId: map['folderId'] ?? '',
      tags: List<String>.from(map['tags'] ?? []),
      isFavorite: map['isFavorite'] ?? false,
      createdAt: DateTime.parse(map['createdAt']),
      modifiedAt: DateTime.parse(map['modifiedAt']),
      pdfPath: map['pdfPath'],
    );
  }

  int get pageCount => pages.length;

  @override
  List<Object?> get props => [
    id,
    name,
    pages,
    folderId,
    tags,
    isFavorite,
    createdAt,
    modifiedAt,
    pdfPath,
  ];
}
