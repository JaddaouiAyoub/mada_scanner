import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import '../../../documents/presentation/screens/edit_page_screen.dart';
import 'package:doc_scanner/core/utils/ui_helpers.dart';
import 'package:doc_scanner/core/utils/path_utils.dart';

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
  }

  Future<void> _cropImage() async {
    debugPrint(
      "DEBUG: [CropScreen] _cropImage called for: ${widget.imagePath}",
    );
    try {
      final croppedFile = await ImageCropper().cropImage(
        sourcePath: PathUtils.normalizePath(widget.imagePath),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Document',
            toolbarColor: Colors.black,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: false,
            backgroundColor: Colors.black,
          ),
          IOSUiSettings(title: 'Crop Document'),
        ],
      );

      if (croppedFile != null) {
        debugPrint(
          "DEBUG: [CropScreen] Image cropped successfully: ${croppedFile.path}",
        );
        if (mounted) {
          debugPrint("DEBUG: [CropScreen] Navigating to EditPageScreen...");
          final editedPath = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EditPageScreen(imagePath: croppedFile.path),
            ),
          );

          debugPrint(
            "DEBUG: [CropScreen] EditPageScreen returned: $editedPath",
          );
          if (editedPath != null && mounted) {
            Navigator.pop(context, editedPath);
          }
        }
      } else {
        debugPrint("DEBUG: [CropScreen] Cropping cancelled by user.");
      }
    } catch (e) {
      debugPrint("DEBUG: [CropScreen] Error during cropping: $e");
      if (mounted) {
        UIHelpers.showSnackBar(context, 'Cropping failed: $e', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          'Preview Capture',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          TextButton(
            onPressed: () {
              // Initial path if no crop needed
              Navigator.pop(context, widget.imagePath);
            },
            child: const Text(
              'Original',
              style: TextStyle(color: Colors.white),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: () {
              // Use original if not cropped, or just trigger crop
              _cropImage();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Image.file(
              File(PathUtils.normalizePath(widget.imagePath)),
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.black,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: _cropImage,
                icon: const Icon(Icons.crop),
                label: const Text('Crop & Rotate'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
