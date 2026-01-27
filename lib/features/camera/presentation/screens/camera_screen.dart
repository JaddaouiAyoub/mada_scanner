import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cunning_document_scanner/cunning_document_scanner.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  Future<void> _startScan() async {
    try {
      final List<String>? pictures = await CunningDocumentScanner.getPictures(
        
      isGalleryImportAllowed: true,
    
      );

      if (mounted && pictures != null && pictures.isNotEmpty) {
        // Return the first picture (assuming single scan for MVP, or return list if architecture supports it)
        Navigator.pop(context, pictures.first);
      } else if (mounted) {
        // User cancelled
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erreur: $e')));
        Navigator.pop(context);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    // Automatically start scanning when screen opens if desired,
    // but for now let's keep it manual or call it after frame build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startScan();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 20),
            Text(
              "Démarrage du scanner...",
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _startScan,
              child: const Text("Réessayer"),
            ),
          ],
        ),
      ),
    );
  }
}
