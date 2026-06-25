import 'package:flutter/material.dart';

import '../../data/repositories/question_repository.dart';
import '../../domain/enums/question_type.dart';
import '../../domain/enums/session_mode.dart';
import '../../domain/models/question_bank.dart';
import 'practice_page.dart';

class RandomPracticeSetupPage extends StatefulWidget {
  final QuestionBank bank;

  const RandomPracticeSetupPage({super.key, required this.bank});

  @override
  State<RandomPracticeSetupPage> createState() =>
      _RandomPracticeSetupPageState();
}

class _RandomPracticeSetupPageState extends State<RandomPracticeSetupPage> {
  late Future<Map<QuestionType, int>> _future;
  final Set<QuestionType> _selected = {};
  int _count = 10;

  @override
  void initState() {
    super.initState();
    _future = QuestionRepository().countByType(widget.bank.id!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('随机练习设置')),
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
          final availableCount = _availableCount(counts);

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('选择题型', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(
                    children: types.map((type) {
                      final count = counts[type] ?? 0;
                      final enabled = count > 0;
                      return CheckboxListTile(
                        title: Text(type.label),
                        subtitle: Text('$count 题'),
                        value: _selected.contains(type),
                        enabled: enabled,
                        onChanged: enabled
                            ? (value) {
                                setState(() {
                                  if (value == true) {
                                    _selected.add(type);
                                  } else {
                                    _selected.remove(type);
                                  }
                                  if (_count > availableCount) {
                                    _count = availableCount.clamp(1, 999);
                                  }
                                });
                              }
                            : null,
                      );
                    }).toList(),
                  ),
                ),
                Text(
                  '题目数量：$_count / $availableCount',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Slider(
                  value: _count.toDouble(),
                  min: 1,
                  max: availableCount > 0 ? availableCount.toDouble() : 1,
                  divisions: availableCount > 1 ? availableCount - 1 : null,
                  label: _count.toString(),
                  onChanged: availableCount > 0
                      ? (value) => setState(() => _count = value.round())
                      : null,
                ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: availableCount > 0 ? _start : null,
                    child: const Text('开始练习'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  int _availableCount(Map<QuestionType, int> counts) {
    if (_selected.isEmpty) return 0;
    return _selected.fold<int>(0, (sum, t) => sum + (counts[t] ?? 0));
  }

  void _start() {
    final selectedTypes = _selected.toList();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PracticePage(
          bankId: widget.bank.id!,
          mode: SessionMode.random,
          config: {
            'types': selectedTypes.map((t) => t.value).toList(),
            'count': _count,
          },
        ),
      ),
    );
  }
}
