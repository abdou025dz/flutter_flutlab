import 'package:flutter/material.dart';
import '../models/question.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _currentIndex = 0;
  int _score = 0;
  int _selectedIndex = -1;
  bool _answered = false;

  final List<Question> questions = [
    const Question(
      text: "Quelle est la capitale de la France ?",
      options: ["Londres", "Berlin", "Paris", "Madrid"],
      correctIndex: 2, // "Paris" est à l'index 2
    ),
    const Question(
      text: "Combien font 7 × 8 ?",
      options: ["54", "56", "58", "64"],
      correctIndex: 1, // "56" est à l'index 1
    ),
    const Question(
      text: "Quel est le plus grand océan ?",
      options: ["Atlantique", "Indien", "Arctique", "Pacifique"],
      correctIndex: 3,
    ),
    const Question(
      text: "En quelle année a été créé Flutter ?",
      options: ["2015", "2017", "2018", "2020"],
      correctIndex: 2,
    ),
    const Question(
      text: "Quel langage utilise Flutter ?",
      options: ["Kotlin", "Swift", "Dart", "Java"],
      correctIndex: 2,
    ),
  ];

  void _selectAnswer(int index) {
    if (_answered) return;
    setState(() {
      _selectedIndex = index;
      _answered = true;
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
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(score: _score, total: questions.length),
        ),
      );
    }
  }

  Color _getOptionColor(int index) {
    if (!_answered) return Colors.white;
    if (index == questions[_currentIndex].correctIndex)
      return Colors.green.shade100;
    if (index == _selectedIndex) return Colors.red.shade100;
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    final question = questions[_currentIndex];

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz Flutter')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Barre de progression
            LinearProgressIndicator(
              value: (_currentIndex + 1) / questions.length,
            ),
            const SizedBox(height: 8),
            Text(
              'Question ${_currentIndex + 1} / ${questions.length}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),

            // Texte de la question
            Text(
              question.text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),

            // Boutons de réponses générés dynamiquement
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

            const SizedBox(height: 12),

            // Bouton Suivant (visible uniquement après une réponse)
            if (_answered)
              SizedBox(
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
          ],
        ),
      ),
    );
  }
}
