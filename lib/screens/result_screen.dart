import 'package:flutter/material.dart';
import '../models/question.dart';
import '../services/score_service.dart';
import 'category_screen.dart';

class ResultScreen extends StatefulWidget {
  final int score;
  final int total;
  final String category;

  // ── Bonus 2 : Historique ──────────────────────────────
  final List<Question> questions;
  final List<int> userAnswers; // -1 = temps écoulé

  const ResultScreen({
    super.key,
    required this.score,
    required this.total,
    required this.category,
    required this.questions,
    required this.userAnswers,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  // ── Bonus 4 : Meilleur score ──────────────────────────
  int _bestScore = 0;
  bool _isNewRecord = false;

  @override
  void initState() {
    super.initState();
    _handleBestScore();
  }

  Future<void> _handleBestScore() async {
    final previous = await ScoreService.getBestScore(widget.category);
    await ScoreService.saveBestScore(widget.category, widget.score);
    final updated = await ScoreService.getBestScore(widget.category);
    if (mounted) {
      setState(() {
        _bestScore = updated;
        _isNewRecord = widget.score > previous && widget.score > 0;
      });
    }
  }

  double get percentage => (widget.score / widget.total) * 100;

  String get message {
    if (percentage == 100) return '🏆 Parfait ! Excellent travail !';
    if (percentage >= 80) return '🎉 Très bien ! Bravo !';
    if (percentage >= 60) return '👍 Bien ! Continue comme ça !';
    if (percentage >= 40) return '📚 Pas mal, mais à revoir !';
    return '💪 Courage, tu peux mieux faire !';
  }

  Color get scoreColor {
    if (percentage >= 80) return Colors.green;
    if (percentage >= 60) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Résultat'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Score principal ───────────────────────────
            const Icon(Icons.emoji_events, size: 70, color: Colors.amber),
            const SizedBox(height: 12),

            Text(
              '${widget.score} / ${widget.total}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 52,
                fontWeight: FontWeight.bold,
                color: scoreColor,
              ),
            ),

            Text(
              '${percentage.toStringAsFixed(0)} %',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, color: scoreColor),
            ),

            const SizedBox(height: 8),

            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 16),

            // ── Bonus 4 : Meilleur score sauvegardé ───────
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.indigo.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: Colors.indigo.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Meilleur score (${widget.category}) : $_bestScore / ${widget.total}',
                    style: const TextStyle(
                      color: Colors.indigo,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            // Badge "Nouveau record !"
            if (_isNewRecord) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: Colors.amber.withOpacity(0.5)),
                ),
                child: const Text(
                  '🥇 Nouveau record personnel !',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.amber,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 28),

            // ── Bonus 2 : Récapitulatif question par question ──
            const Text(
              '📋 Récapitulatif',
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            ...List.generate(widget.questions.length, (i) {
              final q = widget.questions[i];
              final userIdx = i < widget.userAnswers.length
                  ? widget.userAnswers[i]
                  : -1;
              final isCorrect = userIdx == q.correctIndex;
              final timedOut = userIdx == -1;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isCorrect
                      ? Colors.green.withOpacity(0.07)
                      : Colors.red.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isCorrect
                        ? Colors.green.withOpacity(0.35)
                        : Colors.red.withOpacity(0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Ligne titre
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          isCorrect
                              ? Icons.check_circle
                              : Icons.cancel,
                          color: isCorrect
                              ? Colors.green
                              : Colors.red,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Q${i + 1}. ${q.text}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Réponse de l'utilisateur
                    Padding(
                      padding: const EdgeInsets.only(left: 26),
                      child: timedOut
                          ? const Text(
                              '⏰ Temps écoulé — pas de réponse',
                              style: TextStyle(
                                  color: Colors.orange, fontSize: 13),
                            )
                          : RichText(
                              text: TextSpan(
                                style: const TextStyle(fontSize: 13),
                                children: [
                                  const TextSpan(
                                    text: 'Votre réponse : ',
                                    style: TextStyle(
                                        color: Colors.grey),
                                  ),
                                  TextSpan(
                                    text: q.options[userIdx],
                                    style: TextStyle(
                                      color: isCorrect
                                          ? Colors.green
                                          : Colors.red,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),

                    // Bonne réponse (si faux ou temps écoulé)
                    if (!isCorrect) ...[
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.only(left: 26),
                        child: RichText(
                          text: TextSpan(
                            style: const TextStyle(fontSize: 13),
                            children: [
                              const TextSpan(
                                text: 'Bonne réponse : ',
                                style: TextStyle(color: Colors.grey),
                              ),
                              TextSpan(
                                text: q.options[q.correctIndex],
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),

            const SizedBox(height: 24),

            // Bouton retour aux catégories
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const CategoryScreen()),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                ),
                child: const Text(
                  '🔄 Choisir une catégorie',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
