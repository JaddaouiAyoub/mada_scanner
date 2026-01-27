import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../../../../core/providers/repository_providers.dart';
import '../../domain/entities/document.dart';
import '../../domain/entities/document_page.dart';

class SaveDocumentScreen extends ConsumerStatefulWidget {
  final String imagePath;

  const SaveDocumentScreen({super.key, required this.imagePath});

  @override
  ConsumerState<SaveDocumentScreen> createState() => _SaveDocumentScreenState();
}

class _SaveDocumentScreenState extends ConsumerState<SaveDocumentScreen> {
  final _nameController = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController.text = 'Doc_${DateTime.now().millisecondsSinceEpoch}';
  }

  Future<void> _save() async {
    debugPrint(
      "DEBUG: [SaveDocumentScreen] _save button pressed. Name: ${_nameController.text}",
    );
    if (_nameController.text.isEmpty) {
      debugPrint("DEBUG: [SaveDocumentScreen] Name is empty. Aborting.");
      return;
    }

    setState(() => _isSaving = true);

    try {
      debugPrint("DEBUG: [SaveDocumentScreen] Reading repositories...");
      final docRepo = ref.read(documentRepositoryProvider);
      final pdfRepo = ref.read(pdfRepositoryProvider);

      final appDir = await getApplicationDocumentsDirectory();
      final pdfPath = p.join(appDir.path, '${_nameController.text}.pdf');
      debugPrint("DEBUG: [SaveDocumentScreen] Target PDF path: $pdfPath");

      // 1. Generate PDF
      debugPrint(
        "DEBUG: [SaveDocumentScreen] Generating PDF from image: ${widget.imagePath}...",
      );
      final pdfResult = await pdfRepo.generatePdf([widget.imagePath], pdfPath);

      await pdfResult.fold(
        (failure) async {
          debugPrint(
            "DEBUG: [SaveDocumentScreen] PDF generation failed: ${failure.message}",
          );
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Erreur PDF: ${failure.message}')),
            );
          }
        },
        (path) async {
          debugPrint(
            "DEBUG: [SaveDocumentScreen] PDF generated successfully at: $path",
          );
          // 2. Create Document Entity
          final docId = const Uuid().v4();
          final now = DateTime.now();

          final document = Document(
            id: docId,
            name: _nameController.text,
            pages: [
              DocumentPage(
                id: const Uuid().v4(),
                imagePath: widget.imagePath,
                order: 0,
                createdAt: now,
              ),
            ],
            folderId: 'root', // For now
            createdAt: now,
            modifiedAt: now,
          );
          debugPrint(
            "DEBUG: [SaveDocumentScreen] Created Document entity: ${document.id}",
          );

          // 3. Save to Hive
          debugPrint("DEBUG: [SaveDocumentScreen] Saving to Hive...");
          final saveResult = await docRepo.saveDocument(document);

          saveResult.fold(
            (failure) {
              debugPrint(
                "DEBUG: [SaveDocumentScreen] Hive save failed: ${failure.message}",
              );
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Erreur Stockage: ${failure.message}'),
                  ),
                );
              }
            },
            (_) {
              debugPrint("DEBUG: [SaveDocumentScreen] Hive save success!");
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Document enregistré !')),
                );
                // Go back to home
                debugPrint("DEBUG: [SaveDocumentScreen] Popping back to home.");
                Navigator.popUntil(context, (route) => route.isFirst);
              }
            },
          );
        },
      );
    } catch (e) {
      debugPrint(
        "DEBUG: [SaveDocumentScreen] Unexpected error during save: $e",
      );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erreur inattendue: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Enregistrer le document')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Expanded(
                child: Center(child: Image.file(File(widget.imagePath))),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nom du document',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  child: _isSaving
                      ? const CircularProgressIndicator()
                      : const Text('ENREGISTRER PDF'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
