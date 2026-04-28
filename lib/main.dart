// ================================================
// TP1 — Guess the Number  |  Flutter
// ================================================

import 'package:flutter/material.dart';
import 'dart:math'; // pour Random()

// — Point d'entrée de l'application ——————————————
void main() {
  runApp(const MyApp());
}

// — Widget racine (stateless : ne change jamais) ——
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Guess the Number',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const GamePage(),
    );
  }
}

// — Page principale (stateful : l'état change) ————
class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

// — État associé à GamePage ———————————————————————
class _GamePageState extends State<GamePage> {
  // ================================================
  // VARIABLES D'ÉTAT
  // ================================================

  final TextEditingController _controller = TextEditingController();
  late int _secretNumber;
  int _essais = 0;

  // NIVEAU 1 — Modif 2 : Changez le nombre maximum d'essais de 10 à 7
  static const int _maxEssais = 7;

  // NIVEAU 1 — Modif 1 : Changez la plage de nombres de [1-100] à [1-200]
  String _message = 'Devinez un nombre entre 1 et 200 !'; // FIX: was 100

  bool _jeuTermine = false;

  // NIVEAU 2 — Modif 4 : Affichez un compteur de victoires persistant entre les parties
  int _victoires = 0;

  // ================================================
  // CYCLE DE VIE
  // ================================================

  @override
  void initState() {
    super.initState();
    _genererNombreSecret();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ================================================
  // FONCTIONS METIER
  // ================================================

  // NIVEAU 1 — Modif 1 : Changez la plage de nombres de [1-100] à [1-200]
  void _genererNombreSecret() {
    _secretNumber = Random().nextInt(200) + 1;

    // This shows a temporary message at the bottom of the app screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('TEST MODE: Secret is $_secretNumber'),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.red,
          ),
        );
      }
    });
  }

  void _verifierReponse() {
    if (_jeuTermine) return;

    int? guess = int.tryParse(_controller.text);

    // NIVEAU 1 — Modif 1 : validation aussi mise à jour pour 200
    if (guess == null || guess < 1 || guess > 200) {
      setState(() => _message = '⚠️ Saisissez un nombre entre 1 et 200');
      return;
    }

    setState(() {
      _essais++;

      if (guess == _secretNumber) {
        // NIVEAU 2 — Modif 4 : compteur de victoires persistant entre les parties
        _victoires++;
        _message =
            '🏆 Bravo ! Trouvé en $_essais essai(s) ! Victoires: $_victoires';
        _jeuTermine = true;
      } else if (_essais >= _maxEssais) {
        _message = '😞 Perdu ! Le nombre était $_secretNumber';
        _jeuTermine = true;
      } else if (guess < _secretNumber) {
        // NIVEAU 1 — Modif 3 : Ajoutez l'emoji 🔥 quand il reste seulement 2 essais
        _message = (_maxEssais - _essais <= 2)
            ? '🔥⬆️ Trop petit ! Essai $_essais/$_maxEssais'
            : '⬆️ Trop petit ! Essai $_essais/$_maxEssais';
      } else {
        // NIVEAU 1 — Modif 3 : Ajoutez l'emoji 🔥 quand il reste seulement 2 essais
        _message = (_maxEssais - _essais <= 2)
            ? '🔥⬇️ Trop grand ! Essai $_essais/$_maxEssais'
            : '⬇️ Trop grand ! Essai $_essais/$_maxEssais';
      }
    });

    _controller.clear();
  }

  void _reinitialiser() {
    setState(() {
      _essais = 0;
      _jeuTermine = false;
      // NIVEAU 1 — Modif 1 : message de réinitialisation aussi mis à jour pour 200
      _message =
          'Nouveau jeu ! Devinez un nombre entre 1 et 200.'; // FIX: was 100
      _genererNombreSecret();
    });
    _controller.clear();
  }

  // ================================================
  // INTERFACE (build)
  // ================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🎯 Guess the Number'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // — Titre ——————————————————————————————
            const Text(
              'Trouvez le nombre secret',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            // NIVEAU 1 — Modif 1 : Changez la plage de nombres de [1-100] à [1-200]
            const Text('Entre 1 et 200', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),

            // NIVEAU 2 — Modif 4 : Affichez un compteur de victoires persistant entre les parties
            Text(
              '🏆 Victoires : $_victoires',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.indigo,
              ),
            ),
            const SizedBox(height: 16),

            // — Champ de saisie ————————————————————
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              enabled: !_jeuTermine,
              onSubmitted: (_) => _verifierReponse(),
              decoration: const InputDecoration(
                labelText: 'Votre proposition',
                hintText: 'ex: 42',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.tag),
              ),
            ),
            const SizedBox(height: 16),

            // — Bouton Valider —————————————————————
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _jeuTermine ? null : _verifierReponse,
                child: const Text(
                  '✔ Valider ma réponse',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // NIVEAU 2 — Modif 5 : Colorez le message en vert si victoire, rouge si défaite, orange sinon
            Text(
              _message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: _message.contains('Bravo')
                    ? Colors.green
                    : _message.contains('Perdu')
                        ? Colors.red
                        : Colors.orange,
              ),
            ),
            const SizedBox(height: 24),

            // — Bouton Recommencer —————————————————
            TextButton.icon(
              onPressed: _reinitialiser,
              icon: const Icon(Icons.refresh),
              label: const Text('Recommencer'),
            ),
          ],
        ),
      ),
    );
  }
}
