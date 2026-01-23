import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:todo/src/views/no_internet/no_internet_view.dart';

class NetworkController extends GetxController {
  final Connectivity _connectivity = Connectivity();
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;
  final RxBool isConnected = true.obs;

  bool _isNoInternetScreenOpen = false;

  @override
  void onInit() {
    super.onInit();
    checkConnection();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _updateConnectionStatus,
    );
  }

  Future<void> checkConnection() async {
    List<ConnectivityResult> results = await _connectivity.checkConnectivity();
    _updateConnectionStatus(results);
  }

  void _updateConnectionStatus(List<ConnectivityResult> results) {
    // If any of the results is mobile, wifi, or ethernet, we are connected.
    bool hasConnection =
        results.contains(ConnectivityResult.mobile) ||
        results.contains(ConnectivityResult.wifi) ||
        results.contains(ConnectivityResult.ethernet);

    isConnected.value = hasConnection;

    // Wait for Get to be initialized before navigation
    if (!Get.isRegistered<GetMaterialController>()) {
      return;
    }

    if (!hasConnection) {
      // Offline: Navigate to NoInternetView if not already there
      if (!_isNoInternetScreenOpen) {
        _isNoInternetScreenOpen = true;
        Get.to(
          () => const NoInternetView(),
          preventDuplicates: false, // We handle duplication manually
          fullscreenDialog: true,
          transition: Transition.fadeIn,
          duration: const Duration(milliseconds: 300),
        );
      }
    } else {
      // Online: Go back if the screen is open
      if (_isNoInternetScreenOpen) {
        _isNoInternetScreenOpen = false;
        try {
          if (Get.currentRoute.contains('NoInternetView') ||
              (Get.key.currentContext != null && Get.isOverlaysOpen)) {
            Get.back();
          }
        } catch (e) {
          // Handle case where navigation context is not available
          if (kDebugMode) {
            print('Navigation context not available: $e');
          }
        }
      }
    }
  }

  @override
  void onClose() {
    _connectivitySubscription.cancel();
    super.onClose();
  }
}
