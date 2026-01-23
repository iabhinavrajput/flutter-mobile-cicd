import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:todo/src/controllers/network_controller/network_controler.dart';
import 'package:todo/src/routes/app_pages.dart';
import 'package:todo/src/routes/app_routes.dart';
import 'package:todo/src/services/storage_services/storage_services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  final StorageServices storageServices = Get.put(StorageServices());
  
  final themeData = await storageServices.getTheme();
  
  ThemeMode initialThemeMode = ThemeMode.system;
  if (themeData != null) {
    if (themeData == 'light') {
      initialThemeMode = ThemeMode.light;
    } else if (themeData == 'dark') {
      initialThemeMode = ThemeMode.dark;
    }
  }
  
  runApp(MyApp(initialThemeMode: initialThemeMode));
}

class MyApp extends StatelessWidget {
  final ThemeMode initialThemeMode;
  const MyApp({super.key, required this.initialThemeMode});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: initialThemeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        useMaterial3: true,
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
      ),
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,
      onInit: () {
        Get.put(NetworkController(), permanent: true);
      },
    );
  }
}
