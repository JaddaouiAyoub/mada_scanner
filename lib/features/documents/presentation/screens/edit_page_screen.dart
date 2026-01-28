import 'dart:io';
import 'package:flutter/material.dart';
import 'package:doc_scanner/core/utils/ui_helpers.dart';
import 'package:doc_scanner/core/utils/path_utils.dart';

class EditPageScreen extends StatefulWidget {
  final String imagePath;

  const EditPageScreen({super.key, required this.imagePath});

  @override
  State<EditPageScreen> createState() => _EditPageScreenState();
}

class _EditPageScreenState extends State<EditPageScreen> {
  late String _currentImagePath;
  // Placeholder for filter selection
  String _selectedFilter = 'Original';

  @override
  void initState() {
    super.initState();
    _currentImagePath = widget.imagePath;
  }

  void _applyFilter(String filterName) {
    // TODO: Implement actual image processing with `image` package
    setState(() {
      _selectedFilter = filterName;
    });
    // Simulating processing delay
    UIHelpers.showSnackBar(context, 'Applying $filterName filter...');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Edit Page', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: () {
              Navigator.pop(context, _currentImagePath);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Image.file(
                  File(PathUtils.normalizePath(_currentImagePath)),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            _buildFilterSelector(),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSelector() {
    final filters = ['Original', 'B&W', 'Grayscale', 'Magic V1', 'Magic V2'];

    return Container(
      height: 120,
      color: Colors.black,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = _selectedFilter == filter;

          return GestureDetector(
            onTap: () => _applyFilter(filter),
            child: Container(
              width: 80,
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
              decoration: BoxDecoration(
                border: isSelected
                    ? Border.all(color: Colors.blue, width: 2)
                    : null,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 50,
                    width: 50,
                    color: Colors.grey[800],
                    child: const Icon(Icons.image, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    filter,
                    style: TextStyle(
                      color: isSelected ? Colors.blue : Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
