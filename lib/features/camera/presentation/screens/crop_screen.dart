import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import '../../../documents/presentation/screens/edit_page_screen.dart';
import 'package:doc_scanner/core/utils/ui_helpers.dart';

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
    try {
      final croppedFile = await ImageCropper().cropImage(
        sourcePath: widget.imagePath,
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
        if (mounted) {
          UIHelpers.showSnackBar(context, 'Image cropped successfully');
          // Return the cropped path
          // Navigator.pop(context, croppedFile.path);

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EditPageScreen(
                imagePath: croppedFile.path,
                onSave: (path) {
                  // Pass the final processed image back to home/origin
                  Navigator.pop(context); // Pop Edit Screen
                  Navigator.pop(context, path); // Pop Crop Screen with result
                },
              ),
            ),
          );
        }
      }
    } catch (e) {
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
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Image.file(File(widget.imagePath), fit: BoxFit.contain),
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
