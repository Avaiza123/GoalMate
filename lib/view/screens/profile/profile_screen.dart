import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:goalmate/core/constants/app_styles.dart';
import 'package:goalmate/routes/route_names.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_texts.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_icons.dart';
import '../../../view_model/profile_view_model.dart';

class ProfileScreen extends StatelessWidget {
  ProfileScreen({super.key});

  final ProfileViewModel profileViewModel = Get.put(ProfileViewModel());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context); // ✅ Ensure `theme` is locally defined

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.colorScheme.primary,
        title: Text(AppTexts.profile, style: AppStyles.heading1),
        leading: IconButton(
          icon: Icon(AppIcons.back, color: AppColors.icon(context)),
          onPressed: () => Get.toNamed(RouteNames.goalList),
        ),
      ),
      body: Obx(() {
        if (profileViewModel.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final user = profileViewModel.user.value;

        if (user == null) {
          return const Center(child: Text(AppTexts.userNotFound));
        }

        return Padding(
          padding: const EdgeInsets.all(AppSizes.s20),
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Profile Picture
                CircleAvatar(
                  radius: 50,
                  backgroundImage: user.imageUrl.isNotEmpty
                      ? NetworkImage(user.imageUrl)
                      : null,
                  backgroundColor: AppColors.textSecondary,
                  child: user.imageUrl.isEmpty
                      ? Icon(AppIcons.profile, size: 50, color: Colors.white)
                      : null,
                ),
                const SizedBox(height: AppSizes.s20),

                // Info Container
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSizes.s20),
                  decoration: BoxDecoration(
                    color: AppColors.background(context).withOpacity(0.4),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ProfileInfoRow(
                        label: AppTexts.nameLabel,
                        value: user.name,
                        icon: AppIcons.profile,
                      ),
                      ProfileInfoRow(
                        label: AppTexts.emailLabel,
                        value: user.email,
                        icon: AppIcons.email,
                      ),
                      ProfileInfoRow(
                        label: AppTexts.ageLabel,
                        value: user.age.toString(),
                        icon: AppIcons.age,
                      ),
                      ProfileInfoRow(
                        label: AppTexts.interestsLabel,
                        value: user.interests.isNotEmpty
                            ? user.interests.join(', ')
                            : AppTexts.notAvailable,
                        icon: AppIcons.interests,
                      ),
                      ProfileInfoRow(
                        label: AppTexts.achievementsLabel,
                        value: user.achievements.isNotEmpty
                            ? user.achievements.join(', ')
                            : AppTexts.notAvailable,
                        icon: AppIcons.achievements,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSizes.s20),

                // Edit Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => Get.toNamed(RouteNames.editProfile),

                    icon: const Icon(AppIcons.edit, color: Colors.white),
                    label: const Text(
                      AppTexts.editProfile,
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class ProfileInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const ProfileInfoRow({
    Key? key,
    required this.label,
    required this.value,
    required this.icon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: AppSizes.s8),
      padding: const EdgeInsets.all(AppSizes.s12),
      decoration: BoxDecoration(
        color: AppColors.background(context).withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: AppSizes.s20,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: AppSizes.s8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$label:',
                  style: AppStyles.profileTextStyle.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: AppStyles.profileTextStyle,
                  softWrap: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}