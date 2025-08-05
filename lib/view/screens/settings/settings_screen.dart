import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:goalmate/controller/theme_controller.dart';
import 'package:goalmate/view_model/profile_view_model.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_styles.dart';
import '../../../core/constants/app_texts.dart';
import '../../../core/constants/app_icons.dart';
import '../../../routes/route_names.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final ProfileViewModel profileViewModel = Get.put(ProfileViewModel());
  final ThemeController themeController = Get.put(ThemeController());
  final box = GetStorage();


  bool isNotificationOn = true;

  @override
  void initState() {
    super.initState();
    isNotificationOn = box.read('notifications') ?? true;

  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.colorScheme.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: AppColors.textPrimary,
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          AppTexts.settingsTitle,
          style: AppStyles.headingStyle.copyWith(color: AppColors.text(context)),
        ),
        centerTitle: true,
        elevation: 2,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.paddingHorizontal,
          vertical: AppSizes.paddingVertical,
        ),
        children: [
          _buildSectionTitle(AppTexts.appearance),
          Obx(() => SwitchListTile(
            title: Text(AppTexts.darkMode, style: AppStyles.bodyStyle),
            secondary: const Icon(AppIcons.darkMode),
            value: themeController.isDarkMode.value,
            onChanged: themeController.toggleTheme,
          )),
          const Divider(height: AppSizes.sectionSpacing),

          _buildSectionTitle(AppTexts.account),
          ListTile(
            leading: const Icon(AppIcons.profile),
            title: Text(AppTexts.editProfile, style: AppStyles.bodyStyle),
            trailing: const Icon(AppIcons.forward, size: 16),
            onTap: () => Get.toNamed(RouteNames.editProfile),
          ),
          const Divider(height: AppSizes.sectionSpacing),

          _buildSectionTitle(AppTexts.notifications),
          SwitchListTile(
            title: Text(AppTexts.appNotifications, style: AppStyles.bodyStyle),
            secondary: const Icon(AppIcons.notification),
            value: isNotificationOn,
            onChanged: (val) {
              setState(() => isNotificationOn = val);
              box.write('notifications', val);            },
          ),
          const Divider(height: AppSizes.sectionSpacing),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: AppStyles.labelStyle,
      ),
    );
  }
}
