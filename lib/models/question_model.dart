import 'package:cloud_firestore/cloud_firestore.dart';

class QuestionModel {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final String adminId;

  QuestionModel({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.adminId,
  });

  factory QuestionModel.fromMap(Map<String, dynamic> map, String id) {
    return QuestionModel(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      date: _parseDate(map['date']),
      adminId: map['adminId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'date': Timestamp.fromDate(date),
      'adminId': adminId,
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
    } catch (_) {
      // fallthrough to try dynamic toDate
    }
  }

  try {
    // Handles Firestore Timestamp by calling toDate() dynamically so we don't need
    // to import cloud_firestore in the model.
    final maybeDate = (value as dynamic).toDate();
    if (maybeDate is DateTime) return maybeDate;
  } catch (_) {}

  // As a last resort, try parsing the string representation.
  try {
    return DateTime.parse(value.toString());
  } catch (_) {
    return DateTime.fromMillisecondsSinceEpoch(0);
  }
}
