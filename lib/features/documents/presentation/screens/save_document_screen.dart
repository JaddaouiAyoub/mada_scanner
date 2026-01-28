import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../../../../core/providers/repository_providers.dart';
import '../../domain/entities/document.dart';
import '../../domain/entities/document_page.dart';
import '../../../../features/folders/domain/entities/folder.dart';

class SaveDocumentScreen extends ConsumerStatefulWidget {
  final List<String> imagePaths;
  final String? documentId;
  final String? initialName;
  final String? initialFolderId;
  final bool initialIsFavorite;

  const SaveDocumentScreen({
    super.key,
    required this.imagePaths,
    this.documentId,
    this.initialName,
    this.initialFolderId,
    this.initialIsFavorite = false,
  });

  @override
  ConsumerState<SaveDocumentScreen> createState() => _SaveDocumentScreenState();
}

class _SaveDocumentScreenState extends ConsumerState<SaveDocumentScreen> {
  final _nameController = TextEditingController();
  bool _isSaving = false;

  // Folder & Favorites
  String? _selectedFolderId;
  bool _isFavorite = false;

  // TODO: Add folder selection
  // TODO: Add favorites toggle

  @override
  void initState() {
    super.initState();
    _nameController.text =
        widget.initialName ?? 'Doc_${DateTime.now().millisecondsSinceEpoch}';
    _selectedFolderId = widget.initialFolderId;
    _isFavorite = widget.initialIsFavorite;
  }

  Future<void> _createNewFolder() async {
    final TextEditingController folderNameController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Nouveau Dossier'),
          content: TextField(
            controller: folderNameController,
            decoration: const InputDecoration(hintText: "Nom du dossier"),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () async {
                if (folderNameController.text.isNotEmpty) {
                  final folderRepo = ref.read(folderRepositoryProvider);
                  final newFolder = Folder(
                    id: const Uuid().v4(),
                    name: folderNameController.text,
                    createdAt: DateTime.now(),
                  );

                  final result = await folderRepo.saveFolder(newFolder);
                  result.fold(
                    (l) => ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Erreur: ${l.message}')),
                    ),
                    (r) {
                      setState(() {
                        _selectedFolderId = newFolder.id;
                      });
                      Navigator.pop(context);
                    },
                  );
                }
              },
              child: const Text('Créer'),
            ),
          ],
        );
      },
    );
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
        "DEBUG: [SaveDocumentScreen] Generating PDF from ${widget.imagePaths.length} images...",
      );
      final pdfResult = await pdfRepo.generatePdf(widget.imagePaths, pdfPath);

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
          final docId = widget.documentId ?? const Uuid().v4();
          final now = DateTime.now();

          // Create Pages
          final pages = widget.imagePaths.asMap().entries.map((entry) {
            return DocumentPage(
              id: const Uuid().v4(),
              imagePath: entry.value,
              order: entry.key,
              createdAt: now,
            );
          }).toList();

          final document = Document(
            id: docId,
            name: _nameController.text,
            pages: pages,
            folderId: _selectedFolderId ?? 'root',
            isFavorite: _isFavorite,
            createdAt: now,
            modifiedAt: now,
          );
          debugPrint(
            "DEBUG: [SaveDocumentScreen] Created Document entity: ${document.id} with ${pages.length} pages",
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
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: widget.imagePaths.length,
                  itemBuilder: (context, index) {
                    return Image.file(
                      File(widget.imagePaths[index]),
                      fit: BoxFit.cover,
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nom du document',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // Folder Selection
              Consumer(
                builder: (context, ref, child) {
                  final foldersAsync = ref.watch(foldersStreamProvider);
                  return Row(
                    children: [
                      Expanded(
                        child: foldersAsync.when(
                          data: (folders) {
                            return DropdownButtonFormField<String>(
                              value: _selectedFolderId,
                              decoration: const InputDecoration(
                                labelText: 'Dossier',
                                border: OutlineInputBorder(),
                              ),
                              items: [
                                const DropdownMenuItem(
                                  value: null,
                                  child: Text("Aucun (Racine)"),
                                ),
                                ...folders.map(
                                  (f) => DropdownMenuItem(
                                    value: f.id,
                                    child: Text(f.name),
                                  ),
                                ),
                              ],
                              onChanged: (value) =>
                                  setState(() => _selectedFolderId = value),
                            );
                          },
                          loading: () => const LinearProgressIndicator(),
                          error: (e, s) => Text("Erreur dossiers: $e"),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.create_new_folder),
                        onPressed: _createNewFolder,
                        tooltip: "Nouveau dossier",
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 16),

              // Favorite Switch
              SwitchListTile(
                title: const Text("Ajouter aux favoris"),
                value: _isFavorite,
                onChanged: (val) => setState(() => _isFavorite = val),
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
