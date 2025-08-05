import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:goalmate/core/services/goal_service.dart';
import 'package:goalmate/data/models/goal_model.dart';
import 'package:goalmate/view_model/base_view_model.dart';

class GoalViewModel extends BaseViewModel {
  final GoalService _goalService = GoalService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final RxList<GoalModel> goals = <GoalModel>[].obs;

  String? get currentUserId => _auth.currentUser?.uid;

  /// Fetch all goals for the current user
  Future<void> fetchGoals({bool forceRefresh = false}) async {
    if (currentUserId == null) return;

    await handleRequest(
      call: () => _goalService.getGoals(currentUserId!),
      onSuccess: (fetchedGoals) {
        goals.assignAll(fetchedGoals);
      },
      onError: (e) {
        showError('Fetch Failed', e.toString());
      },
    );
  }

  /// Add a new goal
  Future<void> addGoal(GoalModel goal) async {
    if (currentUserId == null) return;

    await handleRequest(
      call: () async {
        final newGoal = goal.copyWith(userId: currentUserId);
        await _goalService.addGoal(newGoal);
        return true;
      },
      onSuccess: (_) async {
        await fetchGoals();
      },
      onError: (e) {
        showError('Add Goal Failed', e.toString());
      },
    );
  }

  /// Update an existing goal
  Future<void> updateGoal(GoalModel updatedGoal) async {
    await handleRequest(
      call: () async {
        await _goalService.updateGoal(updatedGoal);
        return true;
      },
      onSuccess: (_) async {
        await fetchGoals();
      },
      onError: (e) {
        showError('Update Goal Failed', e.toString());
      },
    );
  }

  Future<void> deleteGoal(String goalId) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final docRef = FirebaseFirestore.instance.collection('users').doc(uid);
    final docSnapshot = await docRef.get();

    if (!docSnapshot.exists) return;

    final List<dynamic> currentGoals = docSnapshot.data()?['goals'] ?? [];

    // Remove the goal that matches the given goalId
    currentGoals.removeWhere((g) => g['id'] == goalId);

    // Update the Firestore document
    await docRef.update({'goals': currentGoals});

    // Update local list to reflect UI
    goals.removeWhere((goal) => goal.id == goalId);
    goals.refresh();

    print('✅ Goal with ID "$goalId" deleted successfully.');
  }

  // /// Delete a goal and update local list
  // Future<void> deleteGoal(String goalId) async {
  //
  //   if (currentUserId == null) return;
  //
  //   try {
  //     await _goalService.deleteGoal(goalId, currentUserId!);
  //     goals.removeWhere((goal) => goal.id == goalId);
  //   } catch (e) {
  //     print("Delete error: $e");
  //     showError('Delete Failed', e.toString());
  //   }
  // }

  /// Toggle completion status and refresh
  Future<void> toggleGoalStatus(GoalModel goal) async {
    await handleRequest(
      call: () => _goalService.toggleGoalStatus(goal),
      onSuccess: (_) async {
        await fetchGoals();
      },
      onError: (e) {
        showError('Toggle Status Failed', e.toString());
      },
    );
  }
}
