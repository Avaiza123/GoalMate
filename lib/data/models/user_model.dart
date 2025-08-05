class UserModel {
  final String uid;
  final String name;
  final String email;
  final String imageUrl;
  final int age; // ✅ Required
  final List<String> interests; // ✅ Required
  final List<String> achievements; // ✅ Required

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.imageUrl,
    required this.age,
    required this.interests,
    required this.achievements,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      age: map['age'] ?? 0,
      interests: List<String>.from(map['interests'] ?? []),
      achievements: List<String>.from(map['achievements'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'imageUrl': imageUrl,
      'age': age,
      'interests': interests,
      'achievements': achievements,
    };
  }
}
