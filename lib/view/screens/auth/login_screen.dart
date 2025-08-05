import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:goalmate/core/constants/app_colors.dart';
import 'package:goalmate/core/constants/app_texts.dart';
import 'package:goalmate/core/constants/app_styles.dart';
import 'package:goalmate/core/constants/app_sizes.dart';
import 'package:goalmate/routes/route_names.dart';
import 'package:goalmate/view_model/auth_view_model.dart';

class LoginScreen extends StatelessWidget {
  final AuthViewModel authVM = Get.put(AuthViewModel());
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  LoginScreen({super.key});

  void _handleLogin() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      Get.snackbar('Error', 'Email and password cannot be empty');
      return;
    }

    try {
      await authVM.login(email, password);
      Get.toNamed(RouteNames.goalList);
    } catch (e) {
      // Error already handled in ViewModel
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(AppTexts.loginTitle),
        backgroundColor: theme.colorScheme.primary,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSizes.s24),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: AppSizes.s40),
              Icon(
                Icons.lock_outline,
                size: AppSizes.s80,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: AppSizes.s20),
              Text(
                AppTexts.loginSubTitle,
                style: AppStyles.heading2(context),
              ),
              const SizedBox(height: AppSizes.s30),

              // Email TextField
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: AppTexts.emailLabel,
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSizes.textFieldBorderRadius),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.s20),

              // Password TextField
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: AppTexts.passwordLabel,
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSizes.textFieldBorderRadius),
                  ),
                ),
              ),

              // 🔗 Forgot Password
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Get.toNamed(RouteNames.forgotPassword),
                  child: Text(
                    AppTexts.forgotPassword,
                    style: TextStyle(
                      color: AppColors.primary(context),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: AppSizes.s12),

              // 🔐 Login Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(FontAwesomeIcons.arrowRightToBracket),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    padding: const EdgeInsets.symmetric(vertical: AppSizes.s16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSizes.buttonBorderRadius),
                    ),
                  ),
                  onPressed: _handleLogin,
                  label: const Text(
                    AppTexts.loginButton,
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: AppSizes.s20),

              // 👤 Sign Up Text
              TextButton(
                onPressed: () => Get.toNamed(RouteNames.signup),
                child: RichText(
                  text: TextSpan(
                    text: AppTexts.noAccount,
                    style: theme.textTheme.bodyLarge,
                    children: [
                      TextSpan(
                        text: AppTexts.signUp,
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
