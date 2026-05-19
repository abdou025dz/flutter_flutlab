import 'package:shared_preferences/shared_preferences.dart';

// ── Bonus 4 : Persistance du meilleur score ───────────

class ScoreService {
  // Retourne le meilleur score sauvegardé pour une catégorie
  static Future<int> getBestScore(String category) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('best_score_$category') ?? 0;
  }

  // Sauvegarde le score si c'est un nouveau record
  static Future<void> saveBestScore(String category, int score) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt('best_score_$category') ?? 0;
    if (score > current) {
      await prefs.setInt('best_score_$category', score);
    }
  }
}
