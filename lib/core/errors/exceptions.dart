/// Base class for all exceptions in the app
abstract class AppException implements Exception {
  final String message;
  final String? code;

  const AppException(this.message, [this.code]);

  @override
  String toString() => message;
}

/// Exception thrown when a camera operation fails
class CameraException extends AppException {
  const CameraException(super.message, [super.code]);
}

/// Exception thrown when edge detection fails
class EdgeDetectionException extends AppException {
  const EdgeDetectionException(super.message, [super.code]);
}

/// Exception thrown when image processing fails
class ImageProcessingException extends AppException {
  const ImageProcessingException(super.message, [super.code]);
}

/// Exception thrown when PDF generation fails
class PdfGenerationException extends AppException {
  const PdfGenerationException(super.message, [super.code]);
}

/// Exception thrown when storage operations fail
class StorageException extends AppException {
  const StorageException(super.message, [super.code]);
}

/// Exception thrown when OCR fails
class OcrException extends AppException {
  const OcrException(super.message, [super.code]);
}

/// Exception thrown when permission is denied
class PermissionException extends AppException {
  const PermissionException(super.message, [super.code]);
}
