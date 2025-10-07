import 'package:flutter/material.dart';
import '../models/lesson.dart';
import '../data/interactive_lessons_data.dart';
import 'lesson_detail_screen.dart';
import 'economic_history_screen.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final interactiveLessons = InteractiveLessonsData.getLessons();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Learn Trading'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: 2, // Interactive lessons + economic history
        itemBuilder: (context, index) {
          if (index == 0) {
            // Interactive Lessons section
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ExpansionTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.blue,
                  child: const Icon(Icons.quiz, color: Colors.white),
                ),
                title: const Text(
                  'Interactive Lessons with Quizzes',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text('Test your knowledge with progressive difficulty'),
                children: interactiveLessons.map((lesson) {
                  return ListTile(
                    leading: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getDifficultyColor(lesson.difficulty),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        lesson.difficulty.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      lesson.title,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${lesson.quizQuestions.length} questions • ${lesson.estimatedTimeMinutes} min',
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.play_arrow),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => LessonDetailScreen(lesson: lesson),
                        ),
                      );
                    },
                  );
                }).toList(),
              ),
            );
          }
          
          if (index == 1) {
            // Economic History Timeline button
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.purple,
                  child: const Icon(Icons.timeline, color: Colors.white),
                ),
                title: const Text(
                  'Economic History Timeline',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text('Major market events and their impact'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const EconomicHistoryScreen(),
                    ),
                  );
                },
              ),
            );
          }
          
          return const SizedBox(); // Fallback
        },
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Stock Market Basics':
        return Icons.trending_up;
      case 'Political Impact':
        return Icons.account_balance;
      case 'Economic Indicators':
        return Icons.analytics;
      case 'Risk Management':
        return Icons.security;
      default:
        return Icons.school;
    }
  }

  Widget _buildLearningSection(BuildContext context, String title, List<Lesson> lessons, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...lessons.map((lesson) => _buildLessonItem(context, lesson)),
          ],
        ),
      ),
    );
  }

  Widget _buildLessonItem(BuildContext context, Lesson lesson) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: lesson.difficultyColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: lesson.difficultyColor.withOpacity(0.3)),
          ),
          child: Icon(
            Icons.play_circle_outline,
            color: lesson.difficultyColor,
          ),
        ),
        title: Text(
          lesson.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(lesson.description),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: lesson.difficultyColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    lesson.difficultyText,
                    style: TextStyle(
                      color: lesson.difficultyColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 14,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${lesson.estimatedTimeMinutes} min',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => LessonDetailScreen(lesson: lesson),
            ),
          );
        },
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
