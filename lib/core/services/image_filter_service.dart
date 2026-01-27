import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

enum FilterType { original, grayscale, bw, magic }

class ImageFilterService {
  Future<String> applyFilter(String imagePath, FilterType type) async {
    if (type == FilterType.original) return imagePath;

    debugPrint(
      "DEBUG: [ImageFilterService] Applying filter $type to $imagePath",
    );

    // Read the image file
    final file = File(imagePath);
    final bytes = await file.readAsBytes();
    img.Image? originalImage = img.decodeImage(bytes);

    if (originalImage == null) {
      debugPrint("DEBUG: [ImageFilterService] Failed to decode image.");
      return imagePath;
    }

    img.Image processedImage;

    switch (type) {
      case FilterType.grayscale:
        processedImage = img.grayscale(originalImage);
        break;
      case FilterType.bw:
        // Simple thresholding for B&W
        processedImage = img.grayscale(originalImage);
        // This is a naive B&W implementation, ideally we'd use adaptive thresholding
        // For now, let's just use high contrast grayscale or similar if 'threshold' isn't directly available in this version
        // In newer image package versions: luminanceThreshold
        processedImage = img.luminanceThreshold(processedImage, threshold: 0.5);
        break;
      case FilterType.magic:
        // "Magic" usually means auto-enhancing contrast and brightness
        processedImage = img.adjustColor(
          originalImage,
          contrast: 1.5,
          saturation: 1.2,
          brightness: 1.1,
        );
        break;
      default:
        processedImage = originalImage;
    }

    // Save the processed image to a new file to avoid overwriting original immediately?
    // Or overwrite if we want to save space. Let's create a new temp file suffix.
    final dir = file.parent.path;
    final name = file.uri.pathSegments.last;
    final ext = name.split('.').last;
    final baseName = name.split('.').first;

    // Remove previous filter suffix if any
    final cleanName = baseName.contains('_filter_')
        ? baseName.split('_filter_').first
        : baseName;

    final newPath = '$dir/${cleanName}_filter_${type.name}.$ext';

    debugPrint("DEBUG: [ImageFilterService] Saving filtered image to $newPath");
    await File(newPath).writeAsBytes(img.encodeJpg(processedImage));

    return newPath;
  }
}
