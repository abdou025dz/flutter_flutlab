import 'package:flutter/material.dart';
import 'screens/category_screen.dart';

void main() {
  runApp(const QuizApp());
}

class QuizApp extends StatelessWidget {
  const QuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quiz Flutter ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Color(0xffb8bdd9)),
        useMaterial3: true,
      ),
      home: const CategoryScreen(),
    );
  }
}
