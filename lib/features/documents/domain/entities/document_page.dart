import 'package:equatable/equatable.dart';

/// Entity representing a scanned document page
class DocumentPage extends Equatable {
  final String id;
  final String imagePath;
  final String? filterType; // 'original', 'bw', 'grayscale', 'enhanced'
  final int order;
  final String? ocrText;
  final DateTime createdAt;

  const DocumentPage({
    required this.id,
    required this.imagePath,
    this.filterType = 'original',
    required this.order,
    this.ocrText,
    required this.createdAt,
  });

  DocumentPage copyWith({
    String? id,
    String? imagePath,
    String? filterType,
    int? order,
    String? ocrText,
    DateTime? createdAt,
  }) {
    return DocumentPage(
      id: id ?? this.id,
      imagePath: imagePath ?? this.imagePath,
      filterType: filterType ?? this.filterType,
      order: order ?? this.order,
      ocrText: ocrText ?? this.ocrText,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'imagePath': imagePath,
      'filterType': filterType,
      'order': order,
      'ocrText': ocrText,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory DocumentPage.fromMap(Map<String, dynamic> map) {
    return DocumentPage(
      id: map['id'] ?? '',
      imagePath: map['imagePath'] ?? '',
      filterType: map['filterType'],
      order: map['order'] ?? 0,
      ocrText: map['ocrText'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    imagePath,
    filterType,
    order,
    ocrText,
    createdAt,
  ];
}
