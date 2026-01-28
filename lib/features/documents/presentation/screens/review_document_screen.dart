import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:doc_scanner/features/camera/presentation/screens/camera_screen.dart';
import 'package:doc_scanner/features/camera/presentation/screens/crop_screen.dart';
import 'package:doc_scanner/features/documents/presentation/screens/save_document_screen.dart';
import 'package:doc_scanner/core/services/image_filter_service.dart';
import 'package:doc_scanner/core/utils/path_utils.dart';

class ReviewDocumentScreen extends StatefulWidget {
  final List<String> initialImagePaths;
  final String? documentId;
  final String? initialName;
  final String? initialFolderId;
  final bool initialIsFavorite;

  const ReviewDocumentScreen({
    super.key,
    required this.initialImagePaths,
    this.documentId,
    this.initialName,
    this.initialFolderId,
    this.initialIsFavorite = false,
  });

  @override
  State<ReviewDocumentScreen> createState() => _ReviewDocumentScreenState();
}

class _ReviewDocumentScreenState extends State<ReviewDocumentScreen> {
  late List<String> _imagePaths;
  final PageController _pageController = PageController(viewportFraction: 0.85);
  int _currentIndex = 0;
  final ImageFilterService _filterService = ImageFilterService();

  @override
  void initState() {
    super.initState();
    _imagePaths = List.from(widget.initialImagePaths);
  }

  Future<void> _addPage() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Scanner avec l\'appareil'),
              onTap: () async {
                Navigator.pop(context);
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CameraScreen()),
                );
                _handleResult(result);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Importer depuis la galerie'),
              onTap: () async {
                Navigator.pop(context);
                final ImagePicker picker = ImagePicker();
                final List<XFile> images = await picker.pickMultiImage();
                if (images.isNotEmpty) {
                  final paths = images
                      .map((img) => PathUtils.normalizePath(img.path))
                      .toList();
                  _handleResult(paths);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _handleResult(dynamic result) {
    if (result != null) {
      setState(() {
        if (result is List<String>) {
          _imagePaths.addAll(result);
        } else if (result is String) {
          _imagePaths.add(result);
        }
      });
      // Scroll to the new last page
      Future.delayed(const Duration(milliseconds: 300), () {
        if (_pageController.hasClients) {
          _pageController.animateToPage(
            _imagePaths.length - 1,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  Future<void> _cropPage(int index) async {
    final currentPath = _imagePaths[index];
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CropScreen(imagePath: currentPath),
      ),
    );

    if (result != null && result is String) {
      setState(() {
        _imagePaths[index] = result;
      });
    }
  }

  Future<void> _applyFilter(int index) async {
    final currentPath = _imagePaths[index];

    // Show filter dialog
    final FilterType? selectedFilter = await showModalBottomSheet<FilterType>(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        height: 150,
        child: Column(
          children: [
            const Text(
              "Select Filter",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildFilterOption(context, "Original", FilterType.original),
                _buildFilterOption(context, "B&W", FilterType.bw),
                _buildFilterOption(context, "Grayscale", FilterType.grayscale),
                _buildFilterOption(context, "Magic", FilterType.magic),
              ],
            ),
          ],
        ),
      ),
    );

    if (selectedFilter != null) {
      // Show loading indicator
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Applicquation du filtre...')),
      );

      final newPath = await _filterService.applyFilter(
        currentPath,
        selectedFilter,
      );

      if (mounted) {
        setState(() {
          _imagePaths[index] = newPath;
        });
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
      }
    }
  }

  Widget _buildFilterOption(
    BuildContext context,
    String label,
    FilterType type,
  ) {
    return InkWell(
      onTap: () => Navigator.pop(context, type),
      child: Column(
        children: [
          const Icon(Icons.photo_filter, size: 32),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  void _deletePage(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Page?"),
        content: const Text("Are you sure you want to delete this page?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _imagePaths.removeAt(index);
                if (_currentIndex >= _imagePaths.length) {
                  _currentIndex = _imagePaths.length == 0
                      ? 0
                      : _imagePaths.length - 1;
                }
              });
              if (_imagePaths.isEmpty) {
                Navigator.pop(context); // Exit if no pages left
              }
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _onSave() {
    if (_imagePaths.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SaveDocumentScreen(
          imagePaths: _imagePaths,
          documentId: widget.documentId,
          initialName: widget.initialName,
          initialFolderId: widget.initialFolderId,
          initialIsFavorite: widget.initialIsFavorite,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_imagePaths.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Revues (${_imagePaths.length} pages)"),
        actions: [
          IconButton(icon: const Icon(Icons.add_a_photo), onPressed: _addPage),
          TextButton(
            onPressed: _onSave,
            child: const Text(
              "SAVE",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: _imagePaths.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                return AnimatedScale(
                  scale: _currentIndex == index ? 1.0 : 0.9,
                  duration: const Duration(milliseconds: 300),
                  child: Card(
                    elevation: 4,
                    color: Colors.white,
                    margin: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 5,
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Image.file(
                              File(PathUtils.normalizePath(_imagePaths[index])),
                              fit: BoxFit.scaleDown,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 0,
                          right: 8,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            child: Text(
                              "${index + 1}/${_imagePaths.length}",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            color: Theme.of(context).scaffoldBackgroundColor,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildActionButton(
                  Icons.crop,
                  "Crop",
                  () => _cropPage(_currentIndex),
                ),
                _buildActionButton(
                  Icons.filter_b_and_w,
                  "Filter",
                  () => _applyFilter(_currentIndex),
                ),
                _buildActionButton(
                  Icons.delete,
                  "Delete",
                  () => _deletePage(_currentIndex),
                  color: Colors.red,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    IconData icon,
    String label,
    VoidCallback onTap, {
    Color? color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: onTap,
          icon: Icon(icon, color: color),
          iconSize: 28,
          style: IconButton.styleFrom(
            backgroundColor: (color ?? Theme.of(context).primaryColor)
                .withOpacity(0.1),
          ),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: color)),
      ],
    );
  }
}
