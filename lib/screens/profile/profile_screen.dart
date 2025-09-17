import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../models/question_model.dart';
import '../home/question_detail_screen.dart';
import '../../models/solution_model.dart';

class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final user = authService.currentUser;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(constraints.maxWidth > 600 ? 32 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProfileHeader(user?.email ?? '', constraints.maxWidth),
                SizedBox(height: 32),
                _buildStatsSection(context, constraints.maxWidth),
                SizedBox(height: 32),
                _buildQuestionsList(context, constraints.maxWidth),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileHeader(String email, double screenWidth) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(screenWidth > 600 ? 24 : 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[600]!, Colors.blue[400]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: screenWidth > 600 ? 40 : 30,
            backgroundColor: Colors.white,
            child: Icon(
              Icons.person,
              size: screenWidth > 600 ? 40 : 30,
              color: Colors.blue[600],
            ),
          ),
          SizedBox(height: 16),
          Text(
            email,
            style: TextStyle(
              fontSize: screenWidth > 600 ? 20 : 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Keep solving daily questions!',
            style: TextStyle(
              fontSize: screenWidth > 600 ? 16 : 14,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(BuildContext context, double screenWidth) {
    return StreamBuilder<List<SolutionModel>>(
      stream: Provider.of<FirestoreService>(
        context,
      ).getUserSolutions(Provider.of<AuthService>(context).currentUser!.uid),
      builder: (context, solutionSnapshot) {
        return StreamBuilder<List<QuestionModel>>(
          stream: Provider.of<FirestoreService>(context).getQuestions(),
          builder: (context, questionSnapshot) {
            if (!solutionSnapshot.hasData || !questionSnapshot.hasData) {
              return Center(child: CircularProgressIndicator());
            }

            final solvedCount = solutionSnapshot.data!.length;
            final totalCount = questionSnapshot.data!.length;
            final percentage = totalCount > 0
                ? (solvedCount / totalCount * 100).round()
                : 0;

            return Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Solved',
                    solvedCount.toString(),
                    Colors.green,
                    screenWidth,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    'Total',
                    totalCount.toString(),
                    Colors.blue,
                    screenWidth,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    'Progress',
                    '$percentage%',
                    Colors.orange,
                    screenWidth,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    Color color,
    double screenWidth,
  ) {
    return Container(
      padding: EdgeInsets.all(screenWidth > 600 ? 20 : 16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: screenWidth > 600 ? 24 : 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: screenWidth > 600 ? 14 : 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionsList(BuildContext context, double screenWidth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Progress',
          style: TextStyle(
            fontSize: screenWidth > 600 ? 20 : 18,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        SizedBox(height: 16),
        StreamBuilder<List<QuestionModel>>(
          stream: Provider.of<FirestoreService>(context).getQuestions(),
          builder: (context, questionSnapshot) {
            if (!questionSnapshot.hasData) {
              return Center(child: CircularProgressIndicator());
            }

            return StreamBuilder<List<SolutionModel>>(
              stream: Provider.of<FirestoreService>(context).getUserSolutions(
                Provider.of<AuthService>(context).currentUser!.uid,
              ),
              builder: (context, solutionSnapshot) {
                if (!solutionSnapshot.hasData) {
                  return Center(child: CircularProgressIndicator());
                }

                final questions = questionSnapshot.data!;
                final solutions = solutionSnapshot.data!;

                return ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: questions.length,
                  itemBuilder: (context, index) {
                    final question = questions[index];
                    final solution = solutions.firstWhere(
                      (s) => s.questionId == question.id,
                      orElse: () => SolutionModel(
                        id: '',
                        questionId: '',
                        userId: '',
                        solutionText: '',
                        submittedAt: DateTime.now(),
                      ),
                    );
                    final isSolved = solution.questionId.isNotEmpty;

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                QuestionDetailScreen(question: question),
                          ),
                        );
                      },
                      child: _buildQuestionProgressCard(
                        question,
                        isSolved,
                        isSolved ? solution.submittedAt : null,
                        screenWidth,
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildQuestionProgressCard(
    QuestionModel question,
    bool isSolved,
    DateTime? solvedDate,
    double screenWidth,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(screenWidth > 600 ? 20 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSolved ? Colors.green[200]! : Colors.grey[200]!,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: screenWidth > 600 ? 12 : 8,
            height: screenWidth > 600 ? 12 : 8,
            decoration: BoxDecoration(
              color: isSolved ? Colors.green : Colors.grey[400],
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  question.title,
                  style: TextStyle(
                    fontSize: screenWidth > 600 ? 16 : 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  _formatDate(question.date),
                  style: TextStyle(
                    fontSize: screenWidth > 600 ? 14 : 12,
                    color: Colors.grey[600],
                  ),
                ),
                if (isSolved && solvedDate != null) ...[
                  SizedBox(height: 4),
                  Text(
                    'Solved on ${_formatDate(solvedDate)}',
                    style: TextStyle(
                      fontSize: screenWidth > 600 ? 12 : 10,
                      color: Colors.green[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isSolved ? Colors.green[50] : Colors.grey[50],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isSolved ? 'Solved' : 'Not Solved',
              style: TextStyle(
                fontSize: screenWidth > 600 ? 12 : 10,
                color: isSolved ? Colors.green[700] : Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
