import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../features/camera/presentation/screens/camera_screen.dart';
import '../../../../features/camera/presentation/screens/crop_screen.dart';
import '../../../../features/documents/presentation/screens/save_document_screen.dart';
import '../../../../core/utils/path_utils.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/repository_providers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const FoldersListView(),
    const RecentDocumentsView(),
    const FavoritesView(),
    const SettingsView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Doc Scanner'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Navigate to search screen
            },
          ),
        ],
      ),
      body: _screens[_selectedIndex],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // TODO: Navigate to camera screen
          _showScanOptions(context);
        },
        icon: const Icon(Icons.add),
        label: const Text('Scan'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.folder), label: 'Folders'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Recent'),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  void _showScanOptions(BuildContext context) {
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
              title: const Text('Scan with Camera'),
              onTap: () async {
                debugPrint(
                  "DEBUG: [HomeScreen] 'Scan with Camera' tapped. Closing modal.",
                );
                final navigator = Navigator.of(context);
                final messenger = ScaffoldMessenger.of(context);

                navigator.pop(); // Close modal

                debugPrint("DEBUG: [HomeScreen] Navigating to CameraScreen...");
                String? result;
                try {
                  result = await navigator.push(
                    MaterialPageRoute(
                      builder: (context) => const CameraScreen(),
                    ),
                  );
                } catch (e) {
                  debugPrint(
                    "DEBUG: [HomeScreen] Exception during Navigator.push(CameraScreen): $e",
                  );
                }

                debugPrint("DEBUG: [HomeScreen] Scanner returned: $result");
                if (result != null && result is String) {
                  final normalizedPath = PathUtils.normalizePath(result);
                  debugPrint(
                    "DEBUG: [HomeScreen] Normalized path: $normalizedPath",
                  );

                  // Check if file exists and is readable
                  final fileExists = File(normalizedPath).existsSync();
                  debugPrint(
                    "DEBUG: [HomeScreen] Image file exists: $fileExists",
                  );
                  if (fileExists) {
                    try {
                      final bytes = File(normalizedPath).lengthSync();
                      debugPrint(
                        "DEBUG: [HomeScreen] Image file size: $bytes bytes",
                      );
                    } catch (e) {
                      debugPrint(
                        "DEBUG: [HomeScreen] Error reading file size: $e",
                      );
                    }
                  }

                  debugPrint(
                    "DEBUG: [HomeScreen] TRIGGERING PUSH to CropScreen... (using captured navigator)",
                  );
                  try {
                    final croppedPath = await navigator.push(
                      MaterialPageRoute(
                        builder: (context) =>
                            CropScreen(imagePath: normalizedPath),
                      ),
                    );

                    debugPrint(
                      "DEBUG: [HomeScreen] CropScreen returned: $croppedPath",
                    );
                    if (croppedPath != null && croppedPath is String) {
                      final finalPath = PathUtils.normalizePath(croppedPath);
                      debugPrint(
                        "DEBUG: [HomeScreen] Final normalized path: $finalPath",
                      );

                      debugPrint(
                        "DEBUG: [HomeScreen] Navigating to SaveDocumentScreen...",
                      );
                      navigator.push(
                        MaterialPageRoute(
                          builder: (context) =>
                              SaveDocumentScreen(imagePath: finalPath),
                        ),
                      );
                    } else {
                      debugPrint(
                        "DEBUG: [HomeScreen] Cropping/Editing cancelled or returned null.",
                      );
                    }
                  } catch (e) {
                    debugPrint(
                      "DEBUG: [HomeScreen] Exception during Navigator.push(CropScreen): $e",
                    );
                    messenger.showSnackBar(
                      SnackBar(content: Text('Erreur de navigation: $e')),
                    );
                  }
                } else {
                  debugPrint(
                    "DEBUG: [HomeScreen] No result from scanner (User cancelled?).",
                  );
                  // Optional: Show snackbar if needed, but usually cancellation is silent
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Import from Gallery'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Import from gallery
              },
            ),
          ],
        ),
      ),
    );
  }
}

// Placeholder widgets - to be implemented
class FoldersListView extends ConsumerWidget {
  const FoldersListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final docsAsync = ref.watch(documentsStreamProvider);

    return docsAsync.when(
      data: (docs) {
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.2,
          ),
          itemCount: 1, // Only root folder for now
          itemBuilder: (context, index) {
            return Card(
              child: InkWell(
                onTap: () {
                  // TODO: Navigate to folder contents
                },
                borderRadius: BorderRadius.circular(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.folder,
                      size: 64,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Tous les scans',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${docs.length} documents',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('Erreur: $e')),
    );
  }
}

class RecentDocumentsView extends ConsumerWidget {
  const RecentDocumentsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final docs = ref.watch(recentDocumentsProvider);

    if (docs.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Aucun document récent',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: docs.length,
      itemBuilder: (context, index) {
        final doc = docs[index];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
            title: Text(doc.name),
            subtitle: Text(
              'Le ${doc.createdAt.day}/${doc.createdAt.month} à ${doc.createdAt.hour}:${doc.createdAt.minute}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // TODO: Open PDF viewer
            },
          ),
        );
      },
    );
  }
}

class FavoritesView extends StatelessWidget {
  const FavoritesView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.favorite, size: 80, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'No favorites yet',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        ListTile(
          leading: const Icon(Icons.palette),
          title: const Text('Theme'),
          subtitle: const Text('Light / Dark'),
          onTap: () {},
        ),
        ListTile(
          leading: const Icon(Icons.language),
          title: const Text('Language'),
          subtitle: const Text('English'),
          onTap: () {},
        ),
        ListTile(
          leading: const Icon(Icons.info),
          title: const Text('About'),
          onTap: () {},
        ),
      ],
    );
  }
}
