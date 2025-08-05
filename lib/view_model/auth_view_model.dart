import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:goalmate/core/services/auth_service.dart';
import 'package:goalmate/routes/route_names.dart';
import 'package:goalmate/view_model/base_view_model.dart';

class AuthViewModel extends BaseViewModel {
  final AuthService _authService = AuthService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _user;
  User? get user => _user;

  Future<void> login(String email, String password) async {
    await handleRequest(
      call: () => _authService.login(email, password),
      onSuccess: (user) async {
        if (user != null) {
          _user = user;
          final userDoc = await _firestore.collection('users').doc(user.uid).get();

          if (!userDoc.exists) {
            showError('Login Failed', 'User profile not found in Firestore');
          } else {
            debugPrint("Firestore user found: ${userDoc.data()}");
            Get.toNamed(RouteNames.goalList);
          }
        } else {
          showError('Login Failed', 'Login failed. User object is null.');
        }
      },
      onError: (e) {
        showError('Login Failed', e.toString());
        debugPrint("❌ Login error: $e");
      },
    );
  }

  Future<void> signup(String email, String password) async {
    await handleRequest(
      call: () => _authService.signUp(email, password),
      onSuccess: (user) async {
        if (user == null) {
          throw FirebaseAuthException(
            code: 'null-user',
            message: 'Signup failed. FirebaseAuth returned null user.',
          );
        }

        _user = user;
        final uid = user.uid;

        final userMap = {
          'uid': uid,
          'email': email,
          'role': 'user',
          'goals': [],
          'createdAt': Timestamp.now(),
        };

        final profileMap = {
          'name': '',
          'age': 0,
          'imageUrl': '',
          'interests': [],
          'achievements': [],
        };

        await Future.wait([
          _firestore.collection('users').doc(uid).set(userMap),
          _firestore.collection('profiles').doc(uid).set(profileMap),
        ]);

        debugPrint("Firestore documents created for UID: $uid");
        Get.snackbar('Success', 'Account created successfully');
        Get.toNamed(RouteNames.login);
      },
      onError: (e) {
        showError('Signup Failed', e.toString());
        debugPrint("Signup error: $e");
      },
    );
  }

  Future<void> logout() async {
    await _authService.signOut();
    _user = null;
    notifyChildrens();
  }

  void checkLogin() {
    _user = _authService.getCurrentUser();
    notifyChildrens();
  }

  Future<void> resetPassword(String email) async {
    await handleRequest(
      call: () => FirebaseAuth.instance.sendPasswordResetEmail(email: email),
      onSuccess: (_) {
        showSuccess('Success', 'Password reset email sent to $email');
      },
      onError: (e) {
        showError('Reset Failed', e.toString());
      },
    );
  }
}
