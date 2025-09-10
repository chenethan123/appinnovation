import 'package:flutter/material.dart';
import 'quiz_question.dart';

enum LessonDifficulty { beginner, intermediate, advanced }

class Lesson {
  final String id;
  final String title;
  final String description;
  final String difficulty;
  final int estimatedTimeMinutes;
  final String content;
  final List<QuizQuestion> quizQuestions;

  Lesson({
    required this.id,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.estimatedTimeMinutes,
    required this.content,
    this.quizQuestions = const [],
  });

  String get difficultyText {
    switch (LessonDifficulty.values.firstWhere((element) => element.name == difficulty)) {
      case LessonDifficulty.beginner:
        return 'Beginner';
      case LessonDifficulty.intermediate:
        return 'Intermediate';
      case LessonDifficulty.advanced:
        return 'Advanced';
    }
  }

  Color get difficultyColor {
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
