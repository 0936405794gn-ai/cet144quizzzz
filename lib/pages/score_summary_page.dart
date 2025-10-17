// File: lib/pages/score_summary_page.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'user_results_page.dart';

class ScoreSummaryPage extends StatelessWidget {
  const ScoreSummaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Scores'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      // ดึงรายชื่อผู้ใช้ทั้งหมดจาก collection 'users'
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No users found.'));
          }

          final users = snapshot.data!.docs;

          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final userDoc = users[index];
              final userData = userDoc.data() as Map<String, dynamic>;
              final userEmail = userData['email'] ?? 'No Email';
              
              // ไม่แสดง admin ในรายการคะแนน
              if (userData['role'] == 'admin') {
                return const SizedBox.shrink(); // return widget ที่ว่างเปล่า
              }

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(userEmail),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    // เมื่อกด ให้ไปยังหน้าแสดงผลคะแนนของผู้ใช้คนนี้
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => UserResultsPage(
                          userId: userDoc.id, // ส่ง User ID
                          userEmail: userEmail, // ส่ง Email
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}