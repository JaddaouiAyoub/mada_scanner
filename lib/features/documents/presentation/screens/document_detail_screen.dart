import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/repository_providers.dart';
import '../../domain/entities/document.dart';
import 'review_document_screen.dart';
import '../../../../core/utils/path_utils.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class DocumentDetailScreen extends ConsumerStatefulWidget {
  final Document document;

  const DocumentDetailScreen({super.key, required this.document});

  @override
  ConsumerState<DocumentDetailScreen> createState() =>
      _DocumentDetailScreenState();
}

class _DocumentDetailScreenState extends ConsumerState<DocumentDetailScreen> {
  late PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.9);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onEdit() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReviewDocumentScreen(
          initialImagePaths: widget.document.pages
              .map((p) => p.imagePath)
              .toList(),
          documentId: widget.document.id,
          initialName: widget.document.name,
          initialFolderId: widget.document.folderId,
          initialIsFavorite: widget.document.isFavorite,
        ),
      ),
    );
  }

  Future<void> _onShare() async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    try {
      final pdfRepo = ref.read(pdfRepositoryProvider);
      String? pdfPath = widget.document.pdfPath;

      // If no pdfPath or file doesn't exist, generate a temp one
      if (pdfPath == null || !await File(pdfPath).exists()) {
        scaffoldMessenger.showSnackBar(
          const SnackBar(content: Text("Génération du PDF pour le partage...")),
        );

        final tempDir = await getTemporaryDirectory();
        final fileName =
            "${widget.document.name.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.pdf";
        final tempPdfPath = p.join(tempDir.path, fileName);

        final imagePaths = widget.document.pages
            .map((p) => p.imagePath)
            .toList();
        final result = await pdfRepo.generatePdf(imagePaths, tempPdfPath);

        await result.fold(
          (failure) async {
            scaffoldMessenger.showSnackBar(
              SnackBar(
                content: Text(
                  "Erreur lors de la génération: ${failure.message}",
                ),
              ),
            );
          },
          (generatedPath) async {
            await pdfRepo.sharePdf(generatedPath);
          },
        );
      } else {
        await pdfRepo.sharePdf(pdfPath);
      }
    } catch (e) {
      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text("Une erreur est survenue lors du partage: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = widget.document.pages;

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.document.name),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: _onEdit,
              tooltip: 'Modifier',
            ),
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: _onShare,
              tooltip: 'Partager',
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: pages.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  final page = pages[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2.0),
                    child: Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.file(
                        File(PathUtils.normalizePath(page.imagePath)),
                        fit: BoxFit.contain,
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                "Page ${_currentIndex + 1} / ${pages.length}",
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
