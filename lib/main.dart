import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:get/get.dart';
import 'package:s_k_collection/firebase_options.dart';
import 'package:s_k_collection/src/core/bindings/initial_binding.dart';
import 'package:s_k_collection/src/core/constants/app_constants.dart';
import 'package:s_k_collection/src/core/constants/app_theme.dart';
import 'package:s_k_collection/src/core/routes/app_pages.dart';
import 'package:s_k_collection/src/core/services/storage/local_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase initialization fallback to local mock repo: $e');
  }

  final storage = LocalStorageService();
  await storage.init();

  runApp(const SkCollectionApp());
}

class SkCollectionApp extends StatelessWidget {
  const SkCollectionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: '${AppConstants.appName} — ${AppConstants.tagline}',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialBinding: InitialBinding(),
      initialRoute: AppPages.initial,
      getPages: AppPages.pages,
      unknownRoute: AppPages.pages.first,
      defaultTransition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 220),
    );
  }
}
