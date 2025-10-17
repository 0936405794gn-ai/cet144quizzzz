// File: lib/pages/user_results_page.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // อาจจะต้องเพิ่ม dependency intl

class UserResultsPage extends StatelessWidget {
  final String userId;
  final String userEmail;
  const UserResultsPage({super.key, required this.userId, required this.userEmail});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(userEmail),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      // ดึงข้อมูลจาก 'quiz_results' โดยกรองเฉพาะของผู้ใช้คนนี้
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('quiz_results')
            .where('userId', isEqualTo: userId) // <-- กรองข้อมูลด้วย User ID
            .orderBy('completedAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('This user has not completed any quizzes.'));
          }

          final results = snapshot.data!.docs;

          return ListView.builder(
            itemCount: results.length,
            itemBuilder: (context, index) {
              final resultData = results[index].data() as Map<String, dynamic>;
              final score = resultData['score'];
              final total = resultData['totalQuestions'];
              final quizTitle = resultData['quizTitle'] ?? 'Quiz';
              final timestamp = resultData['completedAt'] as Timestamp;
              // จัดรูปแบบวันที่ให้อ่านง่าย
              final formattedDate = DateFormat.yMMMd().add_jm().format(timestamp.toDate());

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text(quizTitle, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Completed on: $formattedDate'),
                  trailing: Text(
                    '$score / $total',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}