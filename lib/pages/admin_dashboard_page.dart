// File: lib/pages/admin_dashboard_page.dart

import 'package:cloud_firestore/cloud_firestore.dart'; // <-- เพิ่ม import Firestore
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'quiz_list_page.dart';
import 'score_summary_page.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: () => FirebaseAuth.instance.signOut(),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // --- (ส่วนที่แก้ไข) Stat Cards ที่ดึงข้อมูลจริง ---
            Row(
              children: [
                // --- StreamBuilder สำหรับนับจำนวน Users ---
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection('users').snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (!snapshot.hasData) {
                        return _buildStatCard(title: 'Users', value: '0', icon: Icons.people, color: Colors.blue);
                      }
                      // นับจำนวน document ใน collection 'users'
                      final userCount = snapshot.data!.docs.length.toString();
                      return _buildStatCard(title: 'Users', value: userCount, icon: Icons.people, color: Colors.blue);
                    },
                  ),
                ),
                const SizedBox(width: 16),
                // --- StreamBuilder สำหรับนับจำนวน Quizzes ---
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection('quizzes').snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (!snapshot.hasData) {
                        return _buildStatCard(title: 'Quizzes', value: '0', icon: Icons.quiz, color: Colors.orange);
                      }
                      // นับจำนวน document ใน collection 'quizzes'
                      final quizCount = snapshot.data!.docs.length.toString();
                      return _buildStatCard(title: 'Quizzes', value: quizCount, icon: Icons.quiz, color: Colors.orange);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // --- Menu Options (เหมือนเดิม) ---
            _buildMenuCard(
              context: context,
              title: 'Manage Quizzes',
              subtitle: 'Create, edit, delete',
              icon: Icons.list_alt,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const QuizListPage(userRole: 'admin')),
                );
              },
            ),
           // ในคลาส AdminDashboardPage
            _buildMenuCard(
             context: context,
            title: 'View Statistics',
            subtitle: 'Scores and performance',
            icon: Icons.bar_chart,
             onTap: () {
               // --- แก้ไขตรงนี้ ---
               Navigator.push(
                context,
                 MaterialPageRoute(builder: (context) => const ScoreSummaryPage()),
             );
             },
            ),
          ],
        ),
      ),
    );
  }

  // --- Widget ช่วยสร้าง Stat Card (เหมือนเดิม) ---
  Widget _buildStatCard({required String title, required String value, required IconData icon, required Color color}) {
    // ... โค้ดส่วนนี้ไม่ต้องแก้ไข ...
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 12),
            Text(title, style: TextStyle(fontSize: 16, color: Colors.grey[600])),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  // --- Widget ช่วยสร้าง Menu Card (เหมือนเดิม) ---
  Widget _buildMenuCard({required BuildContext context, required String title, required String subtitle, required IconData icon, required VoidCallback onTap}) {
    // ... โค้ดส่วนนี้ไม่ต้องแก้ไข ...
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, size: 28, color: Colors.indigo),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      ),
    );
  }
}