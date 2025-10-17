// File: lib/pages/user_home_page.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart'; // <-- ตรวจสอบว่ามีบรรทัดนี้
import 'quiz_list_page.dart'; // <-- ตรวจสอบว่ามีบรรทัดนี้

class UserHomePage extends StatelessWidget {
  const UserHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Available Quizzes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: const QuizListPage(userRole: 'user'),
    );
  }
}