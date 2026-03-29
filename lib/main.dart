// ============================================================
//  ToDo List App
//  Student : Abdul Hadi Arbi
//  ID      : 20k1069
//  Course  : Mobile Application Development (Group Submission)
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'repositories/todo_provider.dart';
import 'repositories/todo_repository.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      // Create the provider with the real SharedPreferences-backed repository.
      create: (_) => TodoProvider(SharedPrefsTodoRepository())..init(),
      child: MaterialApp(
        title: 'ToDo App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF5C6BC0), // Indigo-ish
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
