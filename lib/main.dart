import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/themes/app_theme.dart';
import 'features/folders/presentation/screens/home_screen.dart';
import 'features/documents/data/models/document_model.dart';
import 'features/documents/data/models/document_page_model.dart';
import 'features/folders/data/models/folder_model.dart';
import 'core/providers/settings_providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for local storage
  await Hive.initFlutter();

  // Register adapters
  Hive.registerAdapter(DocumentModelAdapter());
  Hive.registerAdapter(DocumentPageModelAdapter());
  Hive.registerAdapter(FolderModelAdapter());

  // Open boxes
  await Hive.openBox<DocumentModel>('documents');
  await Hive.openBox<FolderModel>('folders');
  await Hive.openBox('settings');

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Global Error Handling
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    // TODO: Send to crash reporting service (e.g., Sentry, Crashlytics)
    debugPrint('Global Flutter Error: ${details.exception}');
  };

  runApp(const ProviderScope(child: DocScannerApp()));
}

class DocScannerApp extends ConsumerWidget {
  const DocScannerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'Mada Scanner',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: const HomeScreen(),
    );
  }
}
