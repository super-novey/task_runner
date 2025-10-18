import 'package:flutter/material.dart';
import 'home_screen.dart';

void main() {
  runApp(const TaskRunnerExampleApp());
}

class TaskRunnerExampleApp extends StatelessWidget {
  const TaskRunnerExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Task Runner Example',
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}
