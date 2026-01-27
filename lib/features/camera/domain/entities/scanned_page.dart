import 'package:equatable/equatable.dart';

class ScannedPage extends Equatable {
  final String originalImagePath;
  final String? croppedImagePath;
  final DateTime createdAt;

  const ScannedPage({
    required this.originalImagePath,
    this.croppedImagePath,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [originalImagePath, croppedImagePath, createdAt];
}
