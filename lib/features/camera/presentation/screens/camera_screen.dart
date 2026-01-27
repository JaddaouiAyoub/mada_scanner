import 'package:flutter/material.dart';
import 'package:flutter_doc_scanner/flutter_doc_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  Future<void> _startScan() async {
    debugPrint("DEBUG: [CameraScreen] Requesting permissions...");
    final status = await Permission.camera.request();
    if (status != PermissionStatus.granted) {
      debugPrint("DEBUG: [CameraScreen] Camera permission denied: $status");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Permission caméra refusée')),
        );
        Navigator.pop(context);
      }
      return;
    }

    debugPrint(
      "DEBUG: [CameraScreen] Starting FlutterDocScanner().getScannedDocumentAsImages()...",
    );
    try {
      // The scanner plugin returns a map with "images" key containing a list
      final Map<dynamic, dynamic>? result = await FlutterDocScanner()
          .getScannedDocumentAsImages();
      debugPrint("DEBUG: [CameraScreen] FlutterDocScanner returned: $result");

      if (mounted) {
        if (result != null && result.containsKey("images")) {
          final List<dynamic> images = result["images"];
          if (images.isNotEmpty) {
            // Convert to List<String>
            final List<String> imagePaths = images
                .map((e) => e.toString())
                .toList();

            debugPrint(
              "DEBUG: [CameraScreen] Success! Popping with ${imagePaths.length} images",
            );
            Navigator.pop(context, imagePaths);
          } else {
            debugPrint("DEBUG: [CameraScreen] Images list is empty.");
            Navigator.pop(context);
          }
        } else {
          debugPrint(
            "DEBUG: [CameraScreen] Result is null or doesn't contain 'images'.",
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      debugPrint("DEBUG: [CameraScreen] Error during scan: $e");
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
      body: SafeArea(
        child: Center(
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
      ),
    );
  }
}
