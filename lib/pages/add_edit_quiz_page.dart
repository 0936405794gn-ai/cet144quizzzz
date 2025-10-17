// File: lib/pages/add_edit_quiz_page.dart

// --- (ส่วนที่แก้ไข) ---
import 'package:cloud_firestore/cloud_firestore.dart'; // <-- แก้จาก . เป็น :
import 'package:flutter/material.dart';

// --- Model Class สำหรับเก็บข้อมูลคำถาม (เหมือนเดิม) ---
class Question {
  String questionText;
  List<String> options;
  String correctAnswer;

  Question({
    this.questionText = '',
    List<String>? options,
    this.correctAnswer = '',
  }) : options = options ?? List.filled(4, '');

  Map<String, dynamic> toMap() {
    return {
      'questionText': questionText,
      'options': options,
      'correctAnswer': correctAnswer,
    };
  }
}

class AddEditQuizPage extends StatefulWidget {
  const AddEditQuizPage({super.key});

  @override
  _AddEditQuizPageState createState() => _AddEditQuizPageState();
}

class _AddEditQuizPageState extends State<AddEditQuizPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isLoading = false;

  final List<Question> _questions = [];

  Future<void> _showAddQuestionDialog() async {
    final newQuestion = await showDialog<Question>(
      context: context,
      builder: (context) => _AddQuestionDialog(),
    );

    if (newQuestion != null) {
      setState(() {
        _questions.add(newQuestion);
      });
    }
  }

  Future<void> _saveQuiz() async {
    if (!_formKey.currentState!.validate()) return;
    if (_questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one question.')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final quizDocRef = await FirebaseFirestore.instance.collection('quizzes').add({
        'title': _titleController.text,
        'description': _descriptionController.text,
        'questionCount': _questions.length,
        'createdAt': Timestamp.now(),
      });

      for (final question in _questions) {
        await quizDocRef.collection('questions').add(question.toMap());
      }

      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save quiz: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add / Edit Quiz'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(controller: _titleController, decoration: const InputDecoration(labelText: 'Title', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Required' : null),
              const SizedBox(height: 16),
              TextFormField(controller: _descriptionController, decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()), maxLines: 3, validator: (v) => v!.isEmpty ? 'Required' : null),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 12),
              Text('Questions (${_questions.length})', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _questions.length,
                itemBuilder: (context, index) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(_questions[index].questionText, maxLines: 1, overflow: TextOverflow.ellipsis),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            _questions.removeAt(index);
                          });
                        },
                      ),
                    ),
                  );
                },
              ),
              if (_questions.isEmpty)
                const Center(child: Text('No questions added yet.', style: TextStyle(color: Colors.grey))),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _showAddQuestionDialog,
                icon: const Icon(Icons.add),
                label: const Text('Add Question'),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveQuiz,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16)),
                child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('Save Quiz'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Widget สำหรับ Dialog เพิ่มคำถาม (เหมือนเดิม) ---
class _AddQuestionDialog extends StatefulWidget {
  @override
  __AddQuestionDialogState createState() => __AddQuestionDialogState();
}

class __AddQuestionDialogState extends State<_AddQuestionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  final List<TextEditingController> _optionControllers = List.generate(4, (_) => TextEditingController());
  int? _correctAnswerIndex;

  @override
  void dispose() {
    _questionController.dispose();
    for (var controller in _optionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addQuestion() {
    if (_formKey.currentState!.validate()) {
      if (_correctAnswerIndex == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select the correct answer.')),
        );
        return;
      }
      final newQuestion = Question(
        questionText: _questionController.text,
        options: _optionControllers.map((c) => c.text).toList(),
        correctAnswer: _optionControllers[_correctAnswerIndex!].text,
      );
      Navigator.of(context).pop(newQuestion);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add New Question'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _questionController,
                decoration: const InputDecoration(labelText: 'Question Text'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              ...List.generate(4, (index) {
                return Row(
                  children: [
                    Radio<int>(
                      value: index,
                      groupValue: _correctAnswerIndex,
                      onChanged: (value) {
                        setState(() {
                          _correctAnswerIndex = value;
                        });
                      },
                    ),
                    Expanded(
                      child: TextFormField(
                        controller: _optionControllers[index],
                        decoration: InputDecoration(labelText: 'Option ${index + 1}'),
                        validator: (v) => v!.isEmpty ? 'Required' : null,
                      ),
                    ),
                  ],
                );
              }),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        ElevatedButton(onPressed: _addQuestion, child: const Text('Add')),
      ],
    );
  }
}