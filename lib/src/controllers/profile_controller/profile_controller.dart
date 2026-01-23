import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:todo/src/controllers/home_controller/fetch_task_controller/fetch_task_controller.dart';
import 'package:todo/src/resources/app_utils/app_utils.dart';
import 'package:todo/src/routes/app_routes.dart';

class ProfileController extends GetxController {
  RxString name = ''.obs;
  RxString email = ''.obs;
  RxBool isUploading = false.obs;
  RxString profileImageUrl = ''.obs;
  RxBool isProfileLoading = true.obs;
  Rx<File?> image = Rx<File?>(null);
  final picker = ImagePicker();
  final uid = FirebaseAuth.instance.currentUser?.uid;
  final _storage = FirebaseStorage.instance;
  final _db = FirebaseDatabase.instance.ref();
  final firebaseAuth = FirebaseAuth.instance;

  Future<void> fetchUser() async {
    try {
      isProfileLoading.value = true;
      final snapshot = await FirebaseDatabase.instance.ref('users/$uid').get();

      if (snapshot.exists) {
        final data = snapshot.value as Map;
        name.value = data['name'] ?? " ";
        email.value = data['email'] ?? " ";
        profileImageUrl.value = data['profile_image'] ?? " ";
      }
    } catch (e) {
      AppUtils.isErrorSnackbar('Error', 'Failed to load profile');
    } finally {
      isProfileLoading.value = false;
    }
  }

  Future<void> pickImage() async {
    final pickedImage = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 60,
    );

    if (pickedImage == null) return;
    image.value = File(pickedImage.path);
    await uploadProfileImage();
  }

  Future<void> uploadProfileImage() async {
    try {
      isUploading.value = true;
      final ref = _storage.ref().child('profile_images/$uid/profile.jpg');
      await ref.putFile(image.value!);
      final downloadUrl = await ref.getDownloadURL();
      await _db.child('users/$uid').update({'profile_image': downloadUrl});
      profileImageUrl.value = downloadUrl;
    } catch (e) {
      AppUtils.isErrorSnackbar('Error', 'Image upload failed');
    } finally {
      isUploading.value = false;
    }
  }

  Future<void> clearProfileImage() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    await _db.child('users/$uid/profile_image').remove();
    profileImageUrl.value = '';
  }

  void signout() async {
    // Stop all Firebase listeners before signing out
    try {
      final fetchTaskController = Get.find<FetchTaskController>();
      fetchTaskController.stopListening();
    } catch (e) {
      // Controller might not exist, continue with logout
    }
    
    await firebaseAuth.signOut();
    AppUtils.isSuccessSnackbar('Success', 'Logout Success');
    Get.offAllNamed(AppRoutes.login);
  }

  @override
  void onInit() {
    super.onInit();
    fetchUser();
  }
}
