class Question {
  final String text; // Le texte de la question
  final List<String> options; // Les réponses possibles
  final int correctIndex; // L'index de la bonne réponse

  const Question({
    required this.text,
    required this.options,
    required this.correctIndex,
  });
}
