import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/question_model.dart';
import '../../models/solution_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../utils/web_tab_opener.dart';

class QuestionDetailScreen extends StatefulWidget {
  final QuestionModel question;

  const QuestionDetailScreen({Key? key, required this.question})
    : super(key: key);

  @override
  _QuestionDetailScreenState createState() => _QuestionDetailScreenState();
}

class _QuestionDetailScreenState extends State<QuestionDetailScreen> {
  final _solutionController = TextEditingController();
  bool _isSubmitting = false;
  SolutionModel? _existingSolution;

  @override
  void initState() {
    super.initState();
    _loadExistingSolution();
  }

  Future<void> _loadExistingSolution() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final firestoreService = Provider.of<FirestoreService>(
      context,
      listen: false,
    );

    if (authService.currentUser != null) {
      final solution = await firestoreService.getUserSolutionForQuestion(
        authService.currentUser!.uid,
        widget.question.id,
      );

      if (solution != null) {
        setState(() {
          _existingSolution = solution;
          _solutionController.text = solution.solutionText;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Question Details'),
        backgroundColor: Colors.white,
        elevation: 1,
        foregroundColor: Colors.blue[800],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(constraints.maxWidth > 600 ? 32 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(
                      constraints.maxWidth > 600 ? 24 : 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue[100]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.question.title,
                                style: TextStyle(
                                  fontSize: constraints.maxWidth > 600
                                      ? 24
                                      : 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue[800],
                                ),
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.blue[600],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _formatDate(widget.question.date),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        Text(
                          widget.question.description,
                          style: TextStyle(
                            fontSize: constraints.maxWidth > 600 ? 18 : 16,
                            color: Colors.grey[700],
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _existingSolution != null
                              ? 'Your Solution'
                              : 'Write Your Solution',
                          style: TextStyle(
                            fontSize: constraints.maxWidth > 600 ? 20 : 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[800],
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: _openOnlineCompiler,
                        icon: Icon(Icons.open_in_new, size: 18),
                        label: Text('Solve Problem'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[600],
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: TextField(
                      controller: _solutionController,
                      maxLines: constraints.maxWidth > 600 ? 12 : 8,
                      decoration: InputDecoration(
                        hintText: 'Enter your solution here...',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(16),
                        hintStyle: TextStyle(color: Colors.grey[500]),
                      ),
                      style: TextStyle(
                        fontSize: constraints.maxWidth > 600 ? 16 : 14,
                        height: 1.5,
                      ),
                      readOnly: _existingSolution != null,
                    ),
                  ),
                  if (_existingSolution != null) ...[
                    SizedBox(height: 16),
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green[200]!),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: Colors.green[600],
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Submitted on ${_formatDate(_existingSolution!.submittedAt)}',
                            style: TextStyle(
                              color: Colors.green[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  SizedBox(height: 24),
                  if (_existingSolution == null)
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _submitSolution,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[600],
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isSubmitting
                            ? CircularProgressIndicator(color: Colors.white)
                            : Text(
                                'Submit Solution',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _submitSolution() async {
    if (_solutionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter a solution before submitting.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final authService = Provider.of<AuthService>(context, listen: false);
    final firestoreService = Provider.of<FirestoreService>(
      context,
      listen: false,
    );

    final solution = SolutionModel(
      id: '',
      questionId: widget.question.id,
      userId: authService.currentUser!.uid,
      solutionText: _solutionController.text.trim(),
      submittedAt: DateTime.now(),
    );

    await firestoreService.submitSolution(solution);

    setState(() {
      _isSubmitting = false;
      _existingSolution = solution;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Solution submitted successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  void dispose() {
    _solutionController.dispose();
    super.dispose();
  }

  Future<void> _openOnlineCompiler() async {
    final uri = Uri.parse(
      'https://www.programiz.com/cpp-programming/online-compiler/',
    );
    try {
      // On web, prefer opening in a new tab/window.
      if (kIsWeb) {
        // Use the web_tab_opener which calls window.open. It returns true on
        // success; if it fails, fall back to url_launcher web opening.
        final opened = await openInNewTab(uri.toString());
        if (opened) return;

        // Fallback to url_launcher for web if the helper failed.
        await launchUrl(uri, webOnlyWindowName: '_blank');
        return;
      }

      // For native platforms, attempt to launch externally.
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        throw Exception('launchUrl returned false');
      }
    } catch (e) {
      // Fallback: inform the user cleanly instead of crashing.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open the online compiler.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
