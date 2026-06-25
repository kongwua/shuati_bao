import 'package:flutter/material.dart';

import '../../domain/models/question_bank.dart';

class QuestionTypeSelectionPage extends StatelessWidget {
  final QuestionBank bank;

  const QuestionTypeSelectionPage({super.key, required this.bank});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('选择题型')),
      body: const Center(child: Text('题型选择页')),
    );
  }
}
