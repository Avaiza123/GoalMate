import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:goalmate/core/services/profile_service.dart';
import 'package:goalmate/data/models/user_model.dart';
import 'package:goalmate/routes/route_names.dart';

class ProfileViewModel extends GetxController {
  final ProfileService _profileService = ProfileService();

  final RxBool isLoading = false.obs;
  final Rxn<UserModel> user = Rxn<UserModel>();

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }
  Future<void> updateProfileFromForm({
    required String uid,
    required String name,
    required String email,
    required String imageUrl,
    required int age,
    required List<String> interests,
    required List<String> achievements,
  }) async {
    isLoading.value = true;
    try {
      final updatedUser = UserModel(
        uid: uid,
        name: name,
        email: email,
        imageUrl: imageUrl,
        age: age,
        interests: interests,
        achievements: achievements,
      );

      await _profileService.updateUserProfile(updatedUser);
      user.value = updatedUser;

      Get.snackbar('Success', 'Profile updated successfully.');
    } catch (e) {
      Get.snackbar('Error', 'Failed to update profile: $e');
    } finally {
      isLoading.value = false;
    }
    Get.toNamed(RouteNames.profile);
  }


  Future<void> fetchProfile() async {
    isLoading.value = true;
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        Get.snackbar('Authentication Error', 'User not logged in.');
        return;
      }

      final profile = await _profileService.getUserProfile(currentUser.uid);
      if (profile != null) {
        user.value = profile;
      } else {
        Get.snackbar('Profile Missing', 'No profile found for this user.');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch profile: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
