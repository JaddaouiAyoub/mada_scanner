import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';

import 'package:doc_scanner/core/themes/app_theme.dart';
import 'package:doc_scanner/core/utils/localization.dart';
import 'package:doc_scanner/core/utils/path_utils.dart';
import 'package:doc_scanner/core/utils/ui_helpers.dart';

/// Preview of a page with access to the native crop & rotate tool.
/// Pops with the resulting image path (or null if unchanged).
class CropScreen extends StatefulWidget {
  final String imagePath;

  const CropScreen({super.key, required this.imagePath});

  @override
  State<CropScreen> createState() => _CropScreenState();
}

class _CropScreenState extends State<CropScreen> {
  @override
  void initState() {
    super.initState();
    // Open the cropper right away — the preview stays as a fallback.
    WidgetsBinding.instance.addPostFrameCallback((_) => _cropImage());
  }

  Future<void> _cropImage() async {
    final title = context.tr('crop_title');
    try {
      final croppedFile = await ImageCropper().cropImage(
        sourcePath: PathUtils.normalizePath(widget.imagePath),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: title,
            toolbarColor: AppColors.darkBg,
            statusBarLight: false,
            toolbarWidgetColor: Colors.white,
            activeControlsWidgetColor: AppColors.primary,
            backgroundColor: AppColors.darkBg,
            cropFrameColor: AppColors.accent,
            cropGridColor: Colors.white24,
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: false,
          ),
          IOSUiSettings(title: title),
        ],
      );

      if (croppedFile != null && mounted) {
        Navigator.pop(context, croppedFile.path);
      }
    } catch (e) {
      debugPrint('[CropScreen] Error during cropping: $e');
      if (mounted) {
        UIHelpers.showSnackBar(
          context,
          '${context.tr('error')}: $e',
          isError: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        backgroundColor: AppColors.darkBg,
        foregroundColor: Colors.white,
        title: Text(
          context.tr('preview'),
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(PathUtils.normalizePath(widget.imagePath)),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white24),
                      ),
                      child: Text(context.tr('keep_original')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _cropImage,
                      icon: const Icon(Icons.crop_rotate_rounded),
                      label: Text(context.tr('crop_rotate')),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
