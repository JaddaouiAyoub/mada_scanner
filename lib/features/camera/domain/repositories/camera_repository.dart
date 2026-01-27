import 'package:doc_scanner/core/errors/result.dart';
import 'package:doc_scanner/features/camera/domain/entities/scanned_page.dart';
import 'package:flutter/widgets.dart';

abstract class CameraRepository {
  Future<Result<ScannedPage>> scanDocument(BuildContext context);
  Future<Result<List<ScannedPage>>> pickFromGallery();
}
