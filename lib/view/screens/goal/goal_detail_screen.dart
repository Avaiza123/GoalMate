import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:goalmate/core/constants/app_styles.dart';
import 'package:goalmate/core/constants/app_colors.dart';
import 'package:goalmate/core/constants/app_texts.dart';
import 'package:goalmate/core/constants/app_sizes.dart';
import 'package:goalmate/core/constants/app_icons.dart';
import 'package:goalmate/data/models/goal_model.dart';
import 'package:goalmate/routes/route_names.dart';
import 'package:goalmate/view_model/goal_view_model.dart';

class GoalDetailScreen extends StatefulWidget {
  const GoalDetailScreen({super.key});

  @override
  State<GoalDetailScreen> createState() => _GoalDetailScreenState();
}

class _GoalDetailScreenState extends State<GoalDetailScreen> {
  late GoalModel goal;
  final GoalViewModel goalViewModel = Get.find<GoalViewModel>();
  bool isUpdating = false;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (args is GoalModel) {
      goal = args;
    } else {
      Get.snackbar("Error", "Invalid goal data");
      Get.back();
    }
  }

  Future<void> _toggleGoalStatus() async {
    if (goal.id == null || isUpdating) return;

    setState(() => isUpdating = true);

    final newStatus = goal.status == 'complete' ? 'incomplete' : 'complete';
    final updatedGoal = goal.copyWith(status: newStatus);

    try {
      await goalViewModel.updateGoal(updatedGoal);

      setState(() {
        goal = updatedGoal;
        isUpdating = false;
      });

      if (newStatus == 'complete') {
        Get.defaultDialog(
          title: "🎉 Goal Achieved!",
          middleText: "You've completed your goal 🏆",
          textConfirm: "Awesome!",
          confirmTextColor: Colors.white,
          onConfirm: () => Get.back(),
        );
      }
    } catch (e, s) {
      print("Error updating goal: $e\nStack: $s");
      setState(() => isUpdating = false);
      Get.snackbar("Error", "Failed to update goal status");
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppTexts.goalDetails, style: AppStyles.headingStyle.copyWith(color: Colors.white)),
        backgroundColor: theme.colorScheme.primary,
        elevation: 2,
        actions: [
          IconButton(
            icon: Icon(AppIcons.edit, color: Colors.white),
            onPressed: () => Get.toNamed(RouteNames.addEditGoal, arguments: goal),
          ),
        ],
      ),
      backgroundColor: AppColors.background(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.s24),
        child: Container(
          padding: const EdgeInsets.all(AppSizes.s20),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Checkbox & Status
              InkWell(
                onTap: _toggleGoalStatus,
                borderRadius: BorderRadius.circular(100),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: goal.status == 'complete' ? Colors.green : Colors.grey,
                            width: 2,
                          ),
                          color: goal.status == 'complete' ? Colors.green : Colors.transparent,
                        ),
                        child: Icon(
                          Icons.check,
                          color: goal.status == 'complete' ? Colors.white : Colors.transparent,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        goal.status == 'complete' ? AppTexts.statusComplete : AppTexts.statusIncomplete,
                        style: AppStyles.bodyStyle.copyWith(
                          color: goal.status == 'complete' ? Colors.green : Colors.red,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppSizes.s16),

              /// Title Section
              Text("Goal Title", style: AppStyles.headingStyle),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.background(context),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(goal.title, style: AppStyles.bodyStyle),
              ),

              const SizedBox(height: 24),

              /// Description Section
              Text("Description", style: AppStyles.headingStyle),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.background(context),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(AppIcons.description, color: AppColors.icon(context)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        goal.description.isNotEmpty ? goal.description : "No description",
                        style: AppStyles.bodyStyle,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
