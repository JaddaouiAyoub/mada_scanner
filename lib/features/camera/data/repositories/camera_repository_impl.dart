import 'package:dartz/dartz.dart';
import 'package:doc_scanner/core/errors/exceptions.dart';
import 'package:doc_scanner/core/errors/result.dart';
import 'package:doc_scanner/features/camera/domain/entities/scanned_page.dart';
import 'package:doc_scanner/features/camera/domain/repositories/camera_repository.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';
// import 'package:document_scanner_flutter/document_scanner_flutter.dart'; // Will use if available as non-widget

class CameraRepositoryImpl implements CameraRepository {
  final ImagePicker _imagePicker;

  CameraRepositoryImpl({ImagePicker? imagePicker})
    : _imagePicker = imagePicker ?? ImagePicker();

  @override
  Future<Result<ScannedPage>> scanDocument(BuildContext context) async {
    try {
      // Note: document_scanner_flutter is typically a Widget.
      // In Clean Architecture, starting a full-screen UI flow from a Repository is not ideal.
      // Usually, the UI (Presentation Layer) should navigate to the Scanner Widget.
      // Once the scanner plugin returns a file, the UI passes it to a Repository to save/process.

      // However, to satisfy the interface, we might simulate a call or return a result
      // if we were wrapping a native intent scanner (like generic system scanner).

      // For this implementation, we will assume the CameraScreen uses the DocumentScanner widget directly,
      // and this method might be used for an alternative imperative scanner or receive the result.

      // Returning an exception for now as this should likely be UI-driven.
      throw CameraException(
        "Scan initiated from Repository not supported for Widget-based scanner",
      );
    } catch (e) {
      return Left(CameraException(e.toString()));
    }
  }

  @override
  Future<Result<List<ScannedPage>>> pickFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
      );

      if (image != null) {
        final page = ScannedPage(
          originalImagePath: image.path,
          createdAt: DateTime.now(),
        );
        return Right([page]);
      } else {
        return const Right([]); // User canceled
      }
    } catch (e) {
      return Left(CameraException(e.toString()));
    }
  }
}
