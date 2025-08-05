import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:goalmate/data/models/goal_model.dart';
import 'package:goalmate/routes/route_names.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_texts.dart';
import '../../../core/constants/app_styles.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/constants/app_sizes.dart';

class AddEditGoalScreen extends StatefulWidget {
  const AddEditGoalScreen({super.key});

  @override
  State<AddEditGoalScreen> createState() => _AddEditGoalScreenState();
}

class _AddEditGoalScreenState extends State<AddEditGoalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  GoalModel? editingGoal;
  bool isCompleted = false;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (args is GoalModel) {
      editingGoal = args;
      _titleController.text = editingGoal!.title;
      _descriptionController.text = editingGoal!.description;
      isCompleted = editingGoal!.status == 'complete';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
  Future<void> _saveGoal() async {
    if (_formKey.currentState!.validate()) {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        Get.snackbar('Error', 'User not logged in');
        return;
      }

      final userRef = FirebaseFirestore.instance.collection('users').doc(user.uid);

      try {
        final userDoc = await userRef.get();
        final data = userDoc.data();
        if (data == null || !data.containsKey('goals')) return;

        List<Map<String, dynamic>> goals = List<Map<String, dynamic>>.from(data['goals']);

        if (editingGoal?.id?.isNotEmpty == true) {
          final index = goals.indexWhere((goal) => goal['id'] == editingGoal!.id);
          if (index == -1) return;

          final updatedGoal = editingGoal!.copyWith(
            title: _titleController.text.trim(),
            description: _descriptionController.text.trim(),
            status: isCompleted ? 'complete' : 'incomplete',
          );

          goals[index] = updatedGoal.toMap();
          await userRef.update({'goals': goals});

          Get.snackbar(
            updatedGoal.status == 'complete' ? '🎉 Achievement!' : 'Success',
            updatedGoal.status == 'complete' ? 'Goal marked as completed!' : 'Goal updated',
          );
        } else {
          final newGoal = GoalModel(
            userId: user.uid,
            title: _titleController.text.trim(),
            description: _descriptionController.text.trim(),
            status: isCompleted ? 'complete' : 'incomplete',
          );

          goals.add(newGoal.toMap());
          await userRef.update({'goals': goals});

          Get.snackbar(
            newGoal.status == 'complete' ? '🎉 Achievement!' : 'Success',
            newGoal.status == 'complete' ? 'Goal added and marked as complete!' : 'Goal added',
          );
        }

        Get.offNamed(RouteNames.goalList);
      } catch (e) {
        Get.snackbar('Error', 'Failed to save goal: $e');
      }
    }
  }


  void _cancel() {
    Get.offNamed(RouteNames.goalList);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.background(context),
      appBar: AppBar(
        title: Text(editingGoal != null ? 'Edit Goal' : AppTexts.addEditGoal),
        backgroundColor: theme.colorScheme.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: AppStyles.headingStyle.copyWith(color: AppColors.text(context)),
        elevation: 4,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.padding),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTextField(
                context: context,
                controller: _titleController,
                label: AppTexts.title,
                icon: AppIcons.title,
                validatorText: AppTexts.enterTitle,
              ),
              const SizedBox(height: AppSizes.s20),
              _buildTextField(
                context: context,
                controller: _descriptionController,
                label: AppTexts.description,
                icon: AppIcons.description,
                validatorText: AppTexts.enterDescription,
                maxLines: 4,
              ),
              const SizedBox(height: AppSizes.s20),
              Row(
                children: [
                  Checkbox(
                    value: isCompleted,
                    onChanged: (value) {
                      setState(() {
                        isCompleted = value ?? false;
                      });
                    },
                    activeColor: theme.colorScheme.primary,
                  ),
                  Text(
                    'Mark as Completed',
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.s30),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 60,
                      child: ElevatedButton.icon(
                        icon: const Icon(AppIcons.save, color: Colors.white),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppSizes.borderRadius),
                          ),
                          elevation: 4,
                        ),
                        onPressed: _saveGoal,
                        label: Text(
                          editingGoal != null ? 'Update' : AppTexts.save,
                          style: AppStyles.buttonTextStyle.copyWith(fontSize: 18),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: AppSizes.s16),
                  Expanded(
                    child: OutlinedButton(

                      onPressed: _cancel,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSizes.buttonHeight,
                        ),
                        side: BorderSide(color: theme.colorScheme.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppSizes.borderRadius),
                        ),
                      ),
                      child: Text(
                        AppTexts.cancel,
                        style: TextStyle(color: theme.colorScheme.primary),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required BuildContext context,
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String validatorText,
    int maxLines = 1,
  }) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
        borderRadius: BorderRadius.circular(AppSizes.borderRadius),
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: theme.colorScheme.primary),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.borderRadius),
          ),
        ),
        validator: (value) => value == null || value.isEmpty ? validatorText : null,
      ),
    );
  }
}
