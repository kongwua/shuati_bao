import 'package:flutter/material.dart';

import '../../domain/models/question_bank.dart';

class MockExamSetupPage extends StatelessWidget {
  final QuestionBank bank;

  const MockExamSetupPage({super.key, required this.bank});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('模拟考试设置')),
      body: const Center(child: Text('模拟考试设置页')),
    );
  }
}
