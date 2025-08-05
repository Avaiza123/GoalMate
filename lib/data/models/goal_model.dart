class GoalModel {
  final String? id;
  final String userId;
  final String title;
  final String description;
  final String status; // 'incomplete' or 'complete'

  GoalModel({
    this.id,
    required this.userId,
    required this.title,
    required this.description,
    this.status = 'incomplete',
  });

  factory GoalModel.fromMap(Map<String, dynamic> map, {String? id}) {

    return GoalModel(
      id: id, // explicitly passed from Firestore doc
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      status: map['status'] ?? 'incomplete',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'description': description,
      'status': status,
    };
  }

  GoalModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    String? status,
  }) {
    return GoalModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
    );
  }
}
