import 'package:flutter/material.dart';
import 'dart:async';
import '../models/question.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  final String category;

  const QuizScreen({super.key, required this.category});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _currentIndex = 0;
  int _score = 0;
  int _selectedIndex = -1;
  bool _answered = false;

  // ── Bonus 1 : Minuteur ────────────────────────────────
  int _timeLeft = 10;
  Timer? _timer;

  // ── Bonus 2 : Historique — mémorise les choix ─────────
  final List<int> _userAnswers = []; // -1 = temps écoulé

  late final List<Question> questions;

  @override
  void initState() {
    super.initState();
    questions = Question.allCategories[widget.category] ?? [];
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ── Bonus 1 : Démarrer / relancer le timer ────────────
  void _startTimer() {
    _timer?.cancel();
    _timeLeft = 10;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_timeLeft > 1) {
          _timeLeft--;
        } else {
          _timeLeft = 0;
          _timeUp();
        }
      });
    });
  }

  void _timeUp() {
    if (_answered) return;
    _timer?.cancel();
    setState(() {
      _answered = true;
      _selectedIndex = -1;
      _userAnswers.add(-1); // -1 = pas de réponse
    });
  }

  void _selectAnswer(int index) {
    if (_answered) return;
    _timer?.cancel();
    setState(() {
      _selectedIndex = index;
      _answered = true;
      _userAnswers.add(index);
      if (index == questions[_currentIndex].correctIndex) {
        _score++;
      }
    });
  }

  void _nextQuestion() {
    if (_currentIndex < questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedIndex = -1;
        _answered = false;
      });
      _startTimer();
    } else {
      _timer?.cancel();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            score: _score,
            total: questions.length,
            category: widget.category,
            questions: questions,
            userAnswers: _userAnswers,
          ),
        ),
      );
    }
  }

  Color _getOptionColor(int index) {
    if (!_answered) return Colors.white;
    if (index == questions[_currentIndex].correctIndex) {
      return Colors.green.shade100;
    }
    if (index == _selectedIndex) return Colors.red.shade100;
    return Colors.white;
  }

  Color get _timerColor {
    if (_timeLeft > 6) return Colors.green;
    if (_timeLeft > 3) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final question = questions[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Barre de progression
            LinearProgressIndicator(
              value: (_currentIndex + 1) / questions.length,
            ),
            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Question ${_currentIndex + 1} / ${questions.length}',
                  style: const TextStyle(color: Colors.grey),
                ),

                // ── Bonus 1 : Affichage du timer ──────────
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _timerColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _timerColor, width: 1.5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.timer, size: 14, color: _timerColor),
                      const SizedBox(width: 4),
                      Text(
                        '$_timeLeft s',
                        style: TextStyle(
                          color: _timerColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ── Bonus 5 : AnimatedSwitcher ─────────────────
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.06, 0),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOut,
                    )),
                    child: child,
                  ),
                );
              },
              child: Text(
                question.text,
                key: ValueKey(
                    _currentIndex), // clé unique = déclenche l'animation
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 32),

            // Boutons de réponse
            ...List.generate(question.options.length, (i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _getOptionColor(i),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: _answered ? null : () => _selectAnswer(i),
                    child: Text(
                      '${String.fromCharCode(65 + i)}. ${question.options[i]}',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              );
            }),

            const SizedBox(height: 8),

            // Message "Temps écoulé"
            if (_answered && _selectedIndex == -1)
              const Center(
                child: Text(
                  '⏰ Temps écoulé !',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

            // Bouton Suivant (apparaît après réponse ou fin du timer)
            if (_answered)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _nextQuestion,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(
                      _currentIndex < questions.length - 1
                          ? '➡ Suivant'
                          : '🏁 Voir le résultat',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
