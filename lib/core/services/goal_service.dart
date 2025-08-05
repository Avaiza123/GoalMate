import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:goalmate/data/models/goal_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class GoalService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String get currentUserId => FirebaseAuth.instance.currentUser?.uid ?? '';


  Future<void> deleteGoal({
    required String userId,
    required String title,
    required String description,
    required String status,
  }) async {
    try {
      final userRef = FirebaseFirestore.instance.collection('users').doc(userId);

      final goalToDelete = {
        'title': title,
        'description': description,
        'status': status,
      };

      await userRef.update({
        'goals': FieldValue.arrayRemove([goalToDelete])
      });

      print('✅ Goal successfully deleted!');
    } catch (e) {
      print('❌ Error deleting goal: $e');
    }
  }

  /// Fetch goals for the given user
  Future<List<GoalModel>> getGoals(String userId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();
      final data = userDoc.data();

      if (data == null || !data.containsKey('goals')) return [];

      final goalsList = data['goals'] as List<dynamic>;
      return goalsList
          .map((goal) => GoalModel.fromMap(Map<String, dynamic>.from(goal)))
          .toList();
    } catch (e) {
      print('Error fetching goals: $e');
      return [];
    }
  }

  /// Add a new goal to the user's goal list
  Future<void> addGoal(GoalModel goal) async {
    try {
      final userRef = _firestore.collection('users').doc(currentUserId);
      final goalMap = goal.toMap();

      await userRef.update({
        'goals': FieldValue.arrayUnion([goalMap])
      });
    } catch (e) {
      print('Error adding goal: $e');
    }
  }

  /// Update an existing goal by replacing the goal with same ID
  Future<void> updateGoal(GoalModel updatedGoal) async {
    try {
      final userRef = _firestore.collection('users').doc(currentUserId);
      final userDoc = await userRef.get();
      final data = userDoc.data();

      if (data == null || !data.containsKey('goals')) return;

      List<Map<String, dynamic>> goals =
      List<Map<String, dynamic>>.from(data['goals']);
      final index = goals.indexWhere((g) => g['id'] == updatedGoal.id);

      if (index == -1) return;

      goals[index] = updatedGoal.toMap();

      await userRef.update({'goals': goals});
    } catch (e) {
      print('Error updating goal: $e');
    }
  }

  // /// Delete a goal by ID
  // Future<void> deleteGoal(String goalId, String userId) async {
  //   final userRef = _firestore.collection('users').doc(userId); // ← Set breakpoint here
  //
  //   try {
  //     final userRef = _firestore.collection('users').doc(userId);
  //     final userDoc = await userRef.get();
  //     final data = userDoc.data();
  //
  //     if (data == null || !data.containsKey('goals')) return;
  //
  //     List<Map<String, dynamic>> goals =
  //     List<Map<String, dynamic>>.from(data['goals']);
  //
  //     goals.removeWhere((goal) => goal['id'] == goalId);
  //
  //     await userRef.update({'goals': goals});
  //   } catch (e) {
  //     print('Error deleting goal: $e');
  //   }
  // }

  /// Toggle a goal's status between 'complete' and 'incomplete'
  Future<void> toggleGoalStatus(GoalModel goal) async {
    try {
      final userRef = _firestore.collection('users').doc(currentUserId);
      final userDoc = await userRef.get();
      final data = userDoc.data();

      if (data == null || !data.containsKey('goals')) return;

      final List<Map<String, dynamic>> goals =
      List<Map<String, dynamic>>.from(data['goals']);

      final index = goals.indexWhere((g) => g['id'] == goal.id);
      if (index == -1) return;

      final currentStatus = goals[index]['status'] as String;
      final newStatus = currentStatus == 'complete' ? 'incomplete' : 'complete';
      goals[index]['status'] = newStatus;

      await userRef.update({'goals': goals});
    } catch (e, s) {
      print('Error toggling goal status: $e\n$s');
    }
  }
}
