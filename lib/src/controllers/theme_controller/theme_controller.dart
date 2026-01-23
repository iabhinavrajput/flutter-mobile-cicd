import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:todo/src/services/storage_services/storage_services.dart';

class ThemeController extends GetxController {
  final StorageServices _storageServices = Get.find<StorageServices>();
  
  RxBool isDarkMode = false.obs;
  
  @override
  void onInit() {
    super.onInit();
    _initializeTheme();
  }

  Future<void> _initializeTheme() async {
    // Get saved theme preference
    final savedTheme = await _storageServices.getTheme();
    
    if (savedTheme != null) {
      // If theme is saved, use it
      isDarkMode.value = savedTheme == 'dark';
    } else {
      // If no saved theme, detect system theme
      final brightness = Get.context != null 
          ? MediaQuery.of(Get.context!).platformBrightness 
          : PlatformDispatcher.instance.platformBrightness;
      isDarkMode.value = brightness == Brightness.dark;
      
      // Save the detected theme
      await _storageServices.saveTheme(isDarkMode.value ? 'dark' : 'light');
    }
    
    // Set the theme
    _updateTheme();
  }

  void toggleTheme() async {
    isDarkMode.value = !isDarkMode.value;
    await _storageServices.saveTheme(isDarkMode.value ? 'dark' : 'light');
    _updateTheme();
  }

  void _updateTheme() {
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
  }
}
