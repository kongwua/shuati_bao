import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/enums/session_mode.dart';
import '../../domain/models/question_bank.dart';
import '../controllers/bank_detail_controller.dart';
import 'mock_exam_setup_page.dart';
import 'practice_page.dart';
import 'question_type_selection_page.dart';
import 'random_practice_setup_page.dart';

class BankDetailPage extends ConsumerWidget {
  final QuestionBank bank;

  const BankDetailPage({super.key, required this.bank});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(bankDetailControllerProvider(bank.id!));

    return Scaffold(
      appBar: AppBar(title: Text(bank.name)),
      body: statsAsync.when(
        data: (stats) => _Body(bank: bank, stats: stats),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('加载失败：$e')),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final QuestionBank bank;
  final BankStats stats;

  const _Body({required this.bank, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StatRow(stats: stats),
          const SizedBox(height: 24),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                _ActionCard(
                  icon: Icons.format_list_numbered,
                  label: SessionMode.sequential.label,
                  onTap: () => _push(context, PracticePage(
                    bankId: bank.id!,
                    mode: SessionMode.sequential,
                  )),
                ),
                _ActionCard(
                  icon: Icons.category,
                  label: SessionMode.byType.label,
                  onTap: () => _push(context, QuestionTypeSelectionPage(bank: bank)),
                ),
                _ActionCard(
                  icon: Icons.shuffle,
                  label: SessionMode.random.label,
                  onTap: () => _push(context, RandomPracticeSetupPage(bank: bank)),
                ),
                _ActionCard(
                  icon: Icons.favorite,
                  label: SessionMode.favorite.label,
                  badge: stats.favoriteCount,
                  onTap: () => _push(context, PracticePage(
                    bankId: bank.id!,
                    mode: SessionMode.favorite,
                  )),
                ),
                _ActionCard(
                  icon: Icons.error_outline,
                  label: SessionMode.wrongBook.label,
                  badge: stats.wrongCount,
                  onTap: () => _push(context, PracticePage(
                    bankId: bank.id!,
                    mode: SessionMode.wrongBook,
                  )),
                ),
                _ActionCard(
                  icon: Icons.assignment,
                  label: SessionMode.mockExam.label,
                  onTap: () => _push(context, MockExamSetupPage(bank: bank)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }
}

class _StatRow extends StatelessWidget {
  final BankStats stats;

  const _StatRow({required this.stats});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        Chip(label: Text('共 ${stats.total} 题')),
        ...stats.typeCounts.entries.map((e) {
          return Chip(label: Text('${e.key.label}: ${e.value}'));
        }),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final int badge;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.label,
    this.badge = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 40, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 8),
                  Text(label, style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            ),
            if (badge > 0)
              Positioned(
                top: 8,
                right: 8,
                child: CircleAvatar(
                  radius: 12,
                  backgroundColor: Theme.of(context).colorScheme.error,
                  child: Text(
                    badge.toString(),
                    style: const TextStyle(fontSize: 12, color: Colors.white),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
