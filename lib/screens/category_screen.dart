import 'package:flutter/material.dart';
import '../models/question.dart';
import '../services/score_service.dart';
import 'quiz_screen.dart';

// ── Bonus 3 : Écran de sélection de catégorie ─────────

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  // Meilleurs scores par catégorie (Bonus 4)
  final Map<String, int> _bestScores = {};

  static const Map<String, String> _emojis = {
    "Culture Générale": "🌍",
    "Sciences": "🔬",
    "Sport": "⚽",
  };

  static const Map<String, Color> _colors = {
    "Culture Générale": Color(0xFF5C6BC0),
    "Sciences": Color(0xFF26A69A),
    "Sport": Color(0xFFEF5350),
  };

  @override
  void initState() {
    super.initState();
    _loadBestScores();
  }

  Future<void> _loadBestScores() async {
    for (final cat in Question.allCategories.keys) {
      final best = await ScoreService.getBestScore(cat);
      if (mounted) {
        setState(() => _bestScores[cat] = best);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = Question.allCategories.keys.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Flutter'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              '🎯 Choisissez une catégorie',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              '5 questions · 10 secondes par question',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 40),
            ...categories.map((category) {
              final emoji = _emojis[category] ?? '❓';
              final color = _colors[category] ?? Colors.indigo;
              final best = _bestScores[category] ?? 0;
              final total = Question.allCategories[category]!.length;

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: SizedBox(
                  height: 80,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QuizScreen(category: category),
                        ),
                      );
                      // Recharge les scores après retour
                      _loadBestScores();
                    },
                    child: Row(
                      children: [
                        const SizedBox(width: 12),
                        Text(emoji, style: const TextStyle(fontSize: 28)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                category,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (best > 0)
                                Text(
                                  '⭐ Meilleur : $best / $total',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.white70,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 16),
                        const SizedBox(width: 12),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
