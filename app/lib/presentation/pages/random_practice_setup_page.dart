import 'package:flutter/material.dart';

import '../../domain/models/question_bank.dart';

class RandomPracticeSetupPage extends StatelessWidget {
  final QuestionBank bank;

  const RandomPracticeSetupPage({super.key, required this.bank});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('随机练习设置')),
      body: const Center(child: Text('随机练习设置页')),
    );
  }
}
