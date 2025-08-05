import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:goalmate/data/models/user_model.dart';

class ProfileService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> updateUserProfile(UserModel user) async {
    await FirebaseFirestore.instance.collection('users').doc(user.uid).update(user.toMap());
  }
  Future<UserModel?> getUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        data['uid'] = doc.id; // Add doc.id as uid manually
        return UserModel.fromMap(data);// ✅ Fix here
      }
    } catch (e) {
      print('Error fetching profile: $e');
    }
    return null;
  }
}
