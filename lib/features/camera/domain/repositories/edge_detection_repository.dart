import 'package:doc_scanner/core/errors/result.dart';

abstract class EdgeDetectionRepository {
  /// Detects edges of a document in the given image path
  /// Returns URL/Path of the cropped image or coordinates
  Future<Result<String>> detectEdges(String imagePath);

  /// Crops the image using the defined edges
  Future<Result<String>> cropImage(String imagePath, dynamic edgeCoordinates);
}
