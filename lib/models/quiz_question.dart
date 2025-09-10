class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctAnswerIndex;
  final String explanation;
  final String difficulty; // 'beginner', 'intermediate', 'advanced'

  QuizQuestion({
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
    required this.explanation,
    required this.difficulty,
  });
}

class QuizResult {
  final int totalQuestions;
  final int correctAnswers;
  final List<bool> answers;
  final double percentage;

  QuizResult({
    required this.totalQuestions,
    required this.correctAnswers,
    required this.answers,
  }) : percentage = (correctAnswers / totalQuestions) * 100;

  bool get isPassing => percentage >= 70;
  
  String get grade {
    if (percentage >= 90) return 'A';
    if (percentage >= 80) return 'B';
    if (percentage >= 70) return 'C';
    if (percentage >= 60) return 'D';
    return 'F';
  }
}
