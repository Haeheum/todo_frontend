import 'package:flutter/material.dart';
import 'package:todo_frontend/src/utils/constants.dart';
import 'package:todo_frontend/src/view/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: kAppTitle,
      home: const HomeScreen(),
    );
  }
}
