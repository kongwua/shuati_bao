import 'package:flutter/material.dart';

import '../../data/repositories/question_repository.dart';
import '../../domain/enums/question_type.dart';
import '../../domain/enums/session_mode.dart';
import '../../domain/models/question_bank.dart';
import 'practice_page.dart';

class QuestionTypeSelectionPage extends StatefulWidget {
  final QuestionBank bank;

  const QuestionTypeSelectionPage({super.key, required this.bank});

  @override
  State<QuestionTypeSelectionPage> createState() =>
      _QuestionTypeSelectionPageState();
}

class _QuestionTypeSelectionPageState
    extends State<QuestionTypeSelectionPage> {
  late Future<Map<QuestionType, int>> _future;

  @override
  void initState() {
    super.initState();
    _future = QuestionRepository().countByType(widget.bank.id!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('选择题型')),
      body: FutureBuilder<Map<QuestionType, int>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('加载失败：${snapshot.error}'));
          }
          final counts = snapshot.data ?? {};
          final types = QuestionType.practiceTypes;

          return ListView.separated(
            itemCount: types.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final type = types[index];
              final count = counts[type] ?? 0;
              return ListTile(
                title: Text(type.label),
                trailing: Text('$count 题'),
                enabled: count > 0,
                onTap: count > 0
                    ? () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PracticePage(
                              bankId: widget.bank.id!,
                              mode: SessionMode.byType,
                              config: {'type': type.value},
                            ),
                          ),
                        )
                    : null,
              );
            },
          );
        },
      ),
    );
  }
}
