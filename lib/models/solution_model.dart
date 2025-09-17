import 'package:cloud_firestore/cloud_firestore.dart';

class SolutionModel {
  final String id;
  final String questionId;
  final String userId;
  final String solutionText;
  final DateTime submittedAt;

  SolutionModel({
    required this.id,
    required this.questionId,
    required this.userId,
    required this.solutionText,
    required this.submittedAt,
  });

  factory SolutionModel.fromMap(Map<String, dynamic> map, String id) {
    return SolutionModel(
      id: id,
      questionId: map['questionId'] ?? '',
      userId: map['userId'] ?? '',
      solutionText: map['solutionText'] ?? '',
      submittedAt: _parseDate(map['submittedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'questionId': questionId,
      'userId': userId,
      'solutionText': solutionText,
      'submittedAt': Timestamp.fromDate(submittedAt),
    };
  }
}

DateTime _parseDate(dynamic value) {
  if (value == null) return DateTime.fromMillisecondsSinceEpoch(0);
  if (value is DateTime) return value;
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  if (value is String) {
    try {
      return DateTime.parse(value);
    } catch (_) {}
  }

  try {
    final maybeDate = (value as dynamic).toDate();
    if (maybeDate is DateTime) return maybeDate;
  } catch (_) {}

  try {
    return DateTime.parse(value.toString());
  } catch (_) {
    return DateTime.fromMillisecondsSinceEpoch(0);
  }
}
