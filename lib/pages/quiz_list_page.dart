// File: lib/pages/quiz_list_page.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart'; // <-- ตรวจสอบว่ามีบรรทัดนี้!
import 'add_edit_quiz_page.dart';
import 'quiz_taking_page.dart';

class QuizListPage extends StatelessWidget {
  final String userRole;
  const QuizListPage({super.key, required this.userRole});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ... (โค้ดที่เหลือของหน้านี้ถูกต้องอยู่แล้ว) ...
      appBar: AppBar(
        title: const Text('Quizzes'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('quizzes').orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No quizzes found.'));
          }
          final quizDocs = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.all(8.0),
            itemCount: quizDocs.length,
            itemBuilder: (context, index) {
              final quizDoc = quizDocs[index];
              final quizData = quizDoc.data() as Map<String, dynamic>;
              final title = quizData['title'] ?? 'No Title';
              final description = quizData['description'] ?? 'No Description';
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
                child: ListTile(
                  title: Text(title),
                  subtitle: Text(description),
                  onTap: () {
                    if (userRole == 'user') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => QuizTakingPage(quizId: quizDoc.id),
                        ),
                      );
                    }
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: userRole == 'admin'
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddEditQuizPage()),
                );
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}