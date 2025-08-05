import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:goalmate/core/constants/app_sizes.dart';
import 'package:goalmate/core/constants/app_texts.dart';
import '../../../view_model/auth_view_model.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_styles.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final AuthViewModel authVM = Get.put(AuthViewModel());
  final TextEditingController emailController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(

        title: Text(
          'Forgot Password',
          style: AppStyles.headingStyle.copyWith(
            color: theme.appBarTheme.foregroundColor ?? Colors.white,
          ),
        ),
          backgroundColor: theme.colorScheme.primary,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSizes.padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: emailController,
              style: AppStyles.bodyStyle.copyWith(
                color: theme.textTheme.bodyLarge?.color,
              ),
              decoration: InputDecoration(
                labelText: 'Email',
                labelStyle: AppStyles.labelStyle,
                filled: true,
                fillColor: theme.colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: Icon(Icons.email, color: theme.iconTheme.color),
              ),
            ),
            const SizedBox(height: AppSizes.spaceBtwItems),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final email = emailController.text.trim();
                  if (email.isNotEmpty) {
                    authVM.resetPassword(emailController.text.trim());
                  } else {
                    Get.snackbar("Error", "Please enter your email");
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSizes.buttonPaddingVertical,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
                  ),
                ),
                child: Text(
                  AppTexts.resetPassword,
                  style: AppStyles.buttonTextStyle.copyWith(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
