import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:goalmate/data/models/user_model.dart';
import '../../../view_model/auth_view_model.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_texts.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_sizes.dart';

class SignupScreen extends StatelessWidget {
  final AuthViewModel authVM = Get.put(AuthViewModel());
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  SignupScreen({super.key});
  Future<void> saveUserToFirestore(UserModel user) async {
    await FirebaseFirestore.instance.collection('users').doc(user.uid).set(user.toMap());
  }
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(AppTexts.signupTitle),
        backgroundColor: theme.colorScheme.primary,
        centerTitle: true,
      ),

      body: Padding(

        padding: const EdgeInsets.all(AppSizes.s24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: emailController,
              decoration: InputDecoration(
                labelText: AppTexts.emailHint,
                prefixIcon: const Icon(AppIcons.email),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.borderRadius),
                ),
              ),
              style: TextStyle(color: AppColors.text(context)),
            ),
            const SizedBox(height: AppSizes.s30),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: AppTexts.passwordHint,
                prefixIcon: const Icon(AppIcons.password),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.borderRadius),
                ),
              ),
              style: TextStyle(color: AppColors.text(context)),
            ),
            const SizedBox(height: AppSizes.s30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  authVM.signup(emailController.text, passwordController.text);
                },
                icon: const Icon(AppIcons.signup),
                label: const Text(
                  AppTexts.signupButton,
                  style: TextStyle(color: AppColors.textDark), // Text color
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.borderRadius),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}