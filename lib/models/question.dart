class Question {
  final String text;
  final List<String> options;
  final int correctIndex;
  final String category;

  const Question({
    required this.text,
    required this.options,
    required this.correctIndex,
    required this.category,
  });

  // ── Bonus 3 : Catégories ──────────────────────────────

  static const List<Question> cultureGenerale = [
    Question(
      text: "Quelle est la capitale de la France ?",
      options: ["Londres", "Berlin", "Paris", "Madrid"],
      correctIndex: 2,
      category: "Culture Générale",
    ),
    Question(
      text: "Quel est le plus grand océan du monde ?",
      options: ["Atlantique", "Indien", "Arctique", "Pacifique"],
      correctIndex: 3,
      category: "Culture Générale",
    ),
    Question(
      text: "En quelle année a été créé Flutter ?",
      options: ["2015", "2017", "2018", "2020"],
      correctIndex: 2,
      category: "Culture Générale",
    ),
    Question(
      text: "Combien y a-t-il de continents sur Terre ?",
      options: ["5", "6", "7", "8"],
      correctIndex: 2,
      category: "Culture Générale",
    ),
    Question(
      text: "Quel langage de programmation utilise Flutter ?",
      options: ["Kotlin", "Swift", "Dart", "Java"],
      correctIndex: 2,
      category: "Culture Générale",
    ),
  ];

  static const List<Question> sciences = [
    Question(
      text: "Quelle est la formule chimique de l'eau ?",
      options: ["CO2", "H2O", "O2", "NaCl"],
      correctIndex: 1,
      category: "Sciences",
    ),
    Question(
      text: "Quelle est la planète la plus proche du Soleil ?",
      options: ["Vénus", "Terre", "Mars", "Mercure"],
      correctIndex: 3,
      category: "Sciences",
    ),
    Question(
      text: "Combien d'os le corps humain adulte possède-t-il ?",
      options: ["186", "196", "206", "216"],
      correctIndex: 2,
      category: "Sciences",
    ),
    Question(
      text: "Quelle est la vitesse de la lumière (en km/s) ?",
      options: ["150 000", "200 000", "250 000", "300 000"],
      correctIndex: 3,
      category: "Sciences",
    ),
    Question(
      text: "Quel organite contient l'ADN dans une cellule ?",
      options: ["Mitochondrie", "Ribosome", "Noyau", "Vacuole"],
      correctIndex: 2,
      category: "Sciences",
    ),
  ];

  static const List<Question> sport = [
    Question(
      text: "Combien de joueurs dans une équipe de football ?",
      options: ["9", "10", "11", "12"],
      correctIndex: 2,
      category: "Sport",
    ),
    Question(
      text: "Dans quelle ville se sont déroulés les JO d'été 2024 ?",
      options: ["Tokyo", "Los Angeles", "Paris", "Londres"],
      correctIndex: 2,
      category: "Sport",
    ),
    Question(
      text: "Quel sport se joue avec un volant ?",
      options: ["Tennis", "Badminton", "Squash", "Ping-pong"],
      correctIndex: 1,
      category: "Sport",
    ),
    Question(
      text: "Combien de joueurs composent une équipe de basketball ?",
      options: ["4", "5", "6", "7"],
      correctIndex: 1,
      category: "Sport",
    ),
    Question(
      text: "Quel pays a remporté la Coupe du Monde FIFA 2022 ?",
      options: ["France", "Brésil", "Argentine", "Allemagne"],
      correctIndex: 2,
      category: "Sport",
    ),
  ];

  static Map<String, List<Question>> get allCategories => {
        "Culture Générale": cultureGenerale,
        "Sciences": sciences,
        "Sport": sport,
      };
}
