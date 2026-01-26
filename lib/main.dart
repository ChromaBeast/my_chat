import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'routes.dart';
import 'pages.dart';
import 'package:firebase_core/firebase_core.dart';
import 'theme.dart';
import 'services/google_sign_in_service.dart';

Future<void> main() async {
  await dotenv.load(fileName: ".env");
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Initialize Google Sign-In service (v7.2.0+)
  // serverClientId is the Web Client ID from Firebase Console
  await GoogleSignInService.instance.initialize(
    serverClientId:
        '1032132536622-vn6koqjvjrf1ce1n118vpl88i5hc9i41.apps.googleusercontent.com',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Super AI',

      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      getPages: AppPages.pages,
      initialRoute: AppRoutes.splash,
    );
  }
}
