import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../../../features/camera/presentation/screens/camera_screen.dart';
import '../../../../features/documents/presentation/screens/review_document_screen.dart';
import '../../../../core/utils/path_utils.dart';
import '../../../../core/utils/ui_helpers.dart';
import '../../../../core/widgets/favorite_button.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/repository_providers.dart';
import '../../../../features/documents/presentation/screens/documents_list_screen.dart';
import '../../../../features/documents/presentation/screens/document_detail_screen.dart';
import '../../domain/entities/folder.dart';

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
        title: const Text('Mada Scanner'),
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
        label: const Icon(Icons.add),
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
                Object? result;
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
                if (result != null) {
                  List<String> imagePaths = [];
                  if (result is List) {
                    imagePaths = result.map((e) => e.toString()).toList();
                  } else if (result is String) {
                    imagePaths = [result];
                  }

                  if (imagePaths.isNotEmpty) {
                    final normalizedPaths = imagePaths
                        .map((p) => PathUtils.normalizePath(p))
                        .toList();

                    debugPrint(
                      "DEBUG: [HomeScreen] Navigating to ReviewDocumentScreen with ${normalizedPaths.length} images...",
                    );

                    // Import here to avoid top-level import issues if file not analyzed yet,
                    // actually better to add import at top, but for replace block efficiency:
                    // We will rely on the fact that ReviewDocumentScreen needs to be imported.
                    // Let's assume user will fix import or I'll add it in a separate block if needed.
                    // ... Wait, I should add the import.
                    // I will use multi_replace to add import.

                    navigator.push(
                      MaterialPageRoute(
                        builder: (context) => ReviewDocumentScreen(
                          initialImagePaths: normalizedPaths,
                        ),
                      ),
                    );
                  }
                } else {
                  debugPrint(
                    "DEBUG: [HomeScreen] No result from scanner (User cancelled?).",
                  );
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Import from Gallery'),
              onTap: () async {
                final navigator = Navigator.of(context);
                navigator.pop(); // Close modal

                final ImagePicker picker = ImagePicker();
                final List<XFile> images = await picker.pickMultiImage();

                if (images.isNotEmpty) {
                  final normalizedPaths = images
                      .map((img) => PathUtils.normalizePath(img.path))
                      .toList();

                  navigator.push(
                    MaterialPageRoute(
                      builder: (context) => ReviewDocumentScreen(
                        initialImagePaths: normalizedPaths,
                      ),
                    ),
                  );
                }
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
    final foldersAsync = ref.watch(foldersStreamProvider);
    final docsAsync = ref.watch(documentsStreamProvider);

    return foldersAsync.when(
      data: (folders) {
        return docsAsync.when(
          data: (docs) {
            // "Nouveau Dossier" + "Tous les scans" + user folders
            final allItems = [
              'add', // Représente le bouton d'ajout
              null, // Représente "Tous les scans"
              ...folders,
            ];

            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.1,
              ),
              itemCount: allItems.length,
              itemBuilder: (context, index) {
                final item = allItems[index];

                if (item == 'add') {
                  return _buildAddFolderCard(context, ref);
                }

                final isRoot = item == null;

                final String name = isRoot
                    ? 'Tous les scans'
                    : (item as Folder).name;
                final String id = isRoot ? 'root' : (item as Folder).id;
                final int count = isRoot
                    ? docs.length
                    : docs.where((d) => d.folderId == id).length;

                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DocumentsListScreen(
                            folderId: isRoot ? null : id,
                            title: name,
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isRoot ? Icons.all_inbox : Icons.folder,
                          size: 48,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(
                            name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$count documents',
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
          error: (e, s) => Center(child: Text('Erreur docs: $e')),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('Erreur dossiers: $e')),
    );
  }

  Widget _buildAddFolderCard(BuildContext context, WidgetRef ref) {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
          style: BorderStyle.solid,
        ),
      ),
      child: InkWell(
        onTap: () => _showCreateFolderDialog(context, ref),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.create_new_folder,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            const Text(
              'Nouveau Dossier',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateFolderDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nouveau dossier'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Nom du dossier'),
          textCapitalization: TextCapitalization.sentences,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                Navigator.pop(context);
                final folder = Folder(
                  id: const Uuid().v4(),
                  name: name,
                  createdAt: DateTime.now(),
                );
                await ref.read(folderRepositoryProvider).saveFolder(folder);
              }
            },
            child: const Text('Créer'),
          ),
        ],
      ),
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
            trailing: FavoriteButton(document: doc),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DocumentDetailScreen(document: doc),
                ),
              );
            },
            onLongPress: () {
              UIHelpers.showDocumentActions(
                context: context,
                ref: ref,
                document: doc,
              );
            },
          ),
        );
      },
    );
  }
}

class FavoritesView extends ConsumerWidget {
  const FavoritesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final docsAsync = ref.watch(documentsStreamProvider);

    return docsAsync.when(
      data: (docs) {
        final favorites = docs.where((doc) => doc.isFavorite).toList();

        if (favorites.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.favorite_border, size: 80, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'Aucun favori pour le moment',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: favorites.length,
          itemBuilder: (context, index) {
            final doc = favorites[index];
            return Card(
              child: ListTile(
                leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
                title: Text(doc.name),
                subtitle: Text(
                  'Le ${doc.createdAt.day}/${doc.createdAt.month} à ${doc.createdAt.hour}:${doc.createdAt.minute}',
                ),
                trailing: FavoriteButton(document: doc),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DocumentDetailScreen(document: doc),
                    ),
                  );
                },
                onLongPress: () {
                  UIHelpers.showDocumentActions(
                    context: context,
                    ref: ref,
                    document: doc,
                  );
                },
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
