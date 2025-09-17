import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/question_model.dart';
import '../models/solution_model.dart';

class FirestoreService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get all questions
  Stream<List<QuestionModel>> getQuestions() {
    return _firestore
        .collection('questions')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => QuestionModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Add a new question (admin only)
  Future<void> addQuestion(QuestionModel question) async {
    try {
      await _firestore.collection('questions').add(question.toMap());
    } catch (e) {
      print('Add question error: $e');
    }
  }

  // Submit solution
  Future<void> submitSolution(SolutionModel solution) async {
    try {
      await _firestore.collection('solutions').add(solution.toMap());
    } catch (e) {
      print('Submit solution error: $e');
    }
  }

  // Get user solutions
  Stream<List<SolutionModel>> getUserSolutions(String userId) {
    return _firestore
        .collection('solutions')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SolutionModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Check if user has solved a question
  Future<bool> hasUserSolvedQuestion(String userId, String questionId) async {
    try {
      QuerySnapshot query = await _firestore
          .collection('solutions')
          .where('userId', isEqualTo: userId)
          .where('questionId', isEqualTo: questionId)
          .get();
      return query.docs.isNotEmpty;
    } catch (e) {
      print('Check solution error: $e');
      return false;
    }
  }

  // Get solution for a specific question by user
  Future<SolutionModel?> getUserSolutionForQuestion(
      String userId, String questionId) async {
    try {
      QuerySnapshot query = await _firestore
          .collection('solutions')
          .where('userId', isEqualTo: userId)
          .where('questionId', isEqualTo: questionId)
          .get();
      
      if (query.docs.isNotEmpty) {
        return SolutionModel.fromMap(
            query.docs.first.data() as Map<String, dynamic>,
            query.docs.first.id);
      }
      return null;
    } catch (e) {
      print('Get user solution error: $e');
      return null;
    }
  }
}
