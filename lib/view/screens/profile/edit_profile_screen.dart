import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:goalmate/core/constants/app_sizes.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../../core/constants/app_texts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../view_model/profile_view_model.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _ageController = TextEditingController();
  final _interestsController = TextEditingController();
  final _achievementsController = TextEditingController();

  final profileViewModel = Get.find<ProfileViewModel>();
  final ImagePicker _picker = ImagePicker();
  File? _pickedImage;

  @override
  void initState() {
    super.initState();
    final user = profileViewModel.user.value;
    if (user != null) {
      _nameController.text = user.name;
      _emailController.text = user.email;
      _imageUrlController.text = user.imageUrl;
      _ageController.text = user.age.toString();
      _interestsController.text = user.interests.join(', ');
      _achievementsController.text = user.achievements.join(', ');
    }
  }

  Future<void> _pickAndUploadImage(String uid) async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final file = File(pickedFile.path);
      final ref = FirebaseStorage.instance
          .ref()
          .child('profile_images')
          .child('$uid.jpg');

      await ref.putFile(file);
      final downloadUrl = await ref.getDownloadURL();

      setState(() {
        _pickedImage = file;
        _imageUrlController.text = downloadUrl;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _imageUrlController.dispose();
    _ageController.dispose();
    _interestsController.dispose();
    _achievementsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppTexts.editProfile),
        backgroundColor: theme.colorScheme.primary,
      ),
      body: Obx(() {
        if (profileViewModel.isLoading.value || profileViewModel.user.value == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                _buildImagePicker(context),
                _buildTextField(_nameController, AppTexts.name),
                _buildTextField(_emailController, AppTexts.email),
                _buildTextField(_ageController, AppTexts.age, isNumber: true),
                _buildTextField(_interestsController, AppTexts.interests),
                _buildTextField(_achievementsController, AppTexts.achievements),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(AppIcons.save, color: Colors.white),
                        label: const Text(AppTexts.update, style: TextStyle(color: Colors.white)),
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            final user = profileViewModel.user.value!;
                            await profileViewModel.updateProfileFromForm(
                              uid: user.uid,
                              name: _nameController.text.trim(),
                              email: _emailController.text.trim(),
                              imageUrl: _imageUrlController.text.trim(),
                              age: int.tryParse(_ageController.text.trim()) ?? 0,
                              interests: _interestsController.text
                                  .split(',')
                                  .map((e) => e.trim())
                                  .where((e) => e.isNotEmpty)
                                  .toList(),
                              achievements: _achievementsController.text
                                  .split(',')
                                  .map((e) => e.trim())
                                  .where((e) => e.isNotEmpty)
                                  .toList(),
                            );
                            await profileViewModel.fetchProfile();
                            Get.back();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(AppIcons.cancel),
                        label: const Text(AppTexts.cancel),
                        onPressed: () => Get.back(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        validator: (value) =>
        value == null || value.trim().isEmpty ? 'Please enter $label' : null,
      ),
    );
  }

  Widget _buildImagePicker(BuildContext context) {
    final imageUrl = _imageUrlController.text;
    final hasImage = _pickedImage != null || imageUrl.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Profile Image", style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 8),
        Row(
          children: [
            CircleAvatar(
              radius: 35,
              backgroundImage: _pickedImage != null
                  ? FileImage(_pickedImage!)
                  : (imageUrl.isNotEmpty
                  ? NetworkImage(imageUrl)
                  : const AssetImage('assets/images/default_avatar.png'))
              as ImageProvider,
            ),
            const SizedBox(width: 16),
            ElevatedButton.icon(
              onPressed: () => _pickAndUploadImage(profileViewModel.user.value!.uid),
              icon: const Icon(Icons.photo_library),
              label: const Text("Select Image"),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.s16),
      ],
    );
  }
}
