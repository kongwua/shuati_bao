import 'package:flutter/material.dart';

import '../controllers/mock_exam_controller.dart';

class MockExamResultPage extends StatelessWidget {
  final MockExamResult result;

  const MockExamResultPage({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scorePercent = result.totalScore > 0
        ? (result.obtainedScore / result.totalScore * 100).round()
        : 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('考试结果'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              '$scorePercent',
              style: theme.textTheme.displayLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: _scoreColor(scorePercent),
              ),
            ),
            Text('得分率', style: theme.textTheme.titleMedium),
            const SizedBox(height: 24),
            _ResultRow(label: '总题数', value: '${result.totalQuestions}'),
            _ResultRow(label: '已作答', value: '${result.answeredCount}'),
            _ResultRow(
              label: '正确',
              value: '${result.correctCount}',
              valueColor: Colors.green,
            ),
            _ResultRow(
              label: '错误',
              value: '${result.wrongCount}',
              valueColor: Colors.red,
            ),
            _ResultRow(
              label: '未作答',
              value: '${result.totalQuestions - result.answeredCount}',
            ),
            _ResultRow(
              label: '用时',
              value: _formatTime(result.elapsedSeconds),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('返回题库'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _scoreColor(int percent) {
    if (percent >= 80) return Colors.green;
    if (percent >= 60) return Colors.orange;
    return Colors.red;
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return               '$m分${s.toString().padLeft(2, '0')}秒';
  }
}

class _ResultRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _ResultRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyLarge),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: valueColor,
                ),
          ),
        ],
      ),
    );
  }
}
