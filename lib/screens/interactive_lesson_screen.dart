import 'package:flutter/material.dart';
import '../models/quiz_question.dart';
import '../models/lesson.dart';

class InteractiveLessonScreen extends StatefulWidget {
  final Lesson lesson;

  const InteractiveLessonScreen({
    super.key,
    required this.lesson,
  });

  @override
  State<InteractiveLessonScreen> createState() => _InteractiveLessonScreenState();
}

class _InteractiveLessonScreenState extends State<InteractiveLessonScreen> {
  int _currentQuestionIndex = 0;
  List<int?> _selectedAnswers = [];
  bool _showExplanation = false;
  bool _quizCompleted = false;
  QuizResult? _quizResult;

  @override
  void initState() {
    super.initState();
    _selectedAnswers = List.filled(widget.lesson.quizQuestions.length, null);
  }

  void _selectAnswer(int answerIndex) {
    setState(() {
      _selectedAnswers[_currentQuestionIndex] = answerIndex;
      _showExplanation = true;
    });
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < widget.lesson.quizQuestions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _showExplanation = false;
      });
    } else {
      _completeQuiz();
    }
  }

  void _previousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() {
        _currentQuestionIndex--;
        _showExplanation = false;
      });
    }
  }

  void _completeQuiz() {
    int correctAnswers = 0;
    for (int i = 0; i < widget.lesson.quizQuestions.length; i++) {
      if (_selectedAnswers[i] == widget.lesson.quizQuestions[i].correctAnswerIndex) {
        correctAnswers++;
      }
    }

    final result = QuizResult(
      totalQuestions: widget.lesson.quizQuestions.length,
      correctAnswers: correctAnswers,
      timeSpent: Duration.zero, // You can track time if needed
    );

    setState(() {
      _quizResult = result;
      _quizCompleted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_quizCompleted) {
      return _buildQuizResults();
    }

    final currentQuestion = widget.lesson.quizQuestions[_currentQuestionIndex];
    
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lesson.title),
        backgroundColor: _getDifficultyColor(widget.lesson.difficulty),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Progress indicator
              LinearProgressIndicator(
                value: (_currentQuestionIndex + 1) / widget.lesson.quizQuestions.length,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(_getDifficultyColor(widget.lesson.difficulty)),
              ),
              const SizedBox(height: 16),
              
              // Question counter
              Text(
                'Question ${_currentQuestionIndex + 1} of ${widget.lesson.quizQuestions.length}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              
              // Difficulty badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getDifficultyColor(currentQuestion.difficulty),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  currentQuestion.difficulty.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // Question
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Text(
                    currentQuestion.question,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              
              // Answer options
              Expanded(
                child: ListView.builder(
                  itemCount: currentQuestion.options.length,
                  itemBuilder: (context, index) {
                    final isSelected = _selectedAnswers[_currentQuestionIndex] == index;
                    final isCorrect = index == currentQuestion.correctAnswerIndex;
                    final showResult = _showExplanation;
                    
                    Color? cardColor;
                    if (showResult) {
                      if (isSelected && isCorrect) {
                        cardColor = Colors.green[100];
                      } else if (isSelected && !isCorrect) {
                        cardColor = Colors.red[100];
                      } else if (isCorrect) {
                        cardColor = Colors.green[50];
                      }
                    }
                    
                    return Card(
                      color: cardColor,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: showResult && isCorrect 
                              ? Colors.green 
                              : showResult && isSelected 
                                  ? Colors.red 
                                  : Theme.of(context).colorScheme.primary,
                          child: Text(
                            String.fromCharCode(65 + index), // A, B, C, D
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          currentQuestion.options[index],
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          overflow: TextOverflow.visible,
                          softWrap: true,
                          maxLines: null,
                        ),
                        trailing: showResult && isCorrect
                            ? const Icon(Icons.check_circle, color: Colors.green)
                            : showResult && isSelected && !isCorrect
                                ? const Icon(Icons.cancel, color: Colors.red)
                                : null,
                        onTap: _showExplanation ? null : () => _selectAnswer(index),
                      ),
                    );
                  },
                ),
              ),
              
              // Explanation
              if (_showExplanation) ...[
                const SizedBox(height: 16),
                Card(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.lightbulb,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Explanation',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Flexible(
                          child: Text(
                            currentQuestion.explanation,
                            softWrap: true,
                            overflow: TextOverflow.visible,
                            maxLines: null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              
              // Navigation buttons
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                  ElevatedButton(
                    onPressed: _currentQuestionIndex > 0 ? _previousQuestion : null,
                    child: const Text('Previous'),
                  ),
                  if (_showExplanation)
                    ElevatedButton(
                      onPressed: _nextQuestion,
                      child: Text(
                        _currentQuestionIndex == widget.lesson.quizQuestions.length - 1
                            ? 'Finish Quiz'
                            : 'Next Question',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuizResults() {
    final result = _quizResult!;
    final isPass = result.isPassing;
    
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.lesson.title} - Results'),
        backgroundColor: isPass ? Colors.green : Colors.orange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Results header
            Card(
              color: isPass ? Colors.green[50] : Colors.orange[50],
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Icon(
                      isPass ? Icons.celebration : Icons.school,
                      size: 64,
                      color: isPass ? Colors.green : Colors.orange,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isPass ? 'Congratulations!' : 'Keep Learning!',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isPass ? Colors.green : Colors.orange,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'You scored ${result.correctAnswers} out of ${result.totalQuestions}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${result.percentage.toStringAsFixed(1)}%',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isPass ? Colors.green : Colors.orange,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _currentQuestionIndex = 0;
                        _selectedAnswers = List.filled(widget.lesson.quizQuestions.length, null);
                        _showExplanation = false;
                        _quizCompleted = false;
                        _quizResult = null;
                      });
                    },
                    child: const Text('Retake Quiz'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                    ),
                    child: const Text('Continue Learning'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'beginner':
        return Colors.green;
      case 'intermediate':
        return Colors.orange;
      case 'advanced':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }
}

class QuizResult {
  final int totalQuestions;
  final int correctAnswers;
  final Duration timeSpent;

  QuizResult({
    required this.totalQuestions,
    required this.correctAnswers,
    required this.timeSpent,
  });

  double get percentage => (correctAnswers / totalQuestions) * 100;
  bool get isPassing => percentage >= 70; // 70% passing grade
}
