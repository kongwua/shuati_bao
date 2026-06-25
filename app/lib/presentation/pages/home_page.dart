import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/question_bank.dart';
import '../controllers/home_controller.dart';
import '../controllers/import_controller.dart';
import 'bank_detail_page.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    _listenForImportResult(context, ref);

    final banksAsync = ref.watch(homeControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('刷题宝'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(homeControllerProvider.notifier).load(),
          ),
        ],
      ),
      body: banksAsync.when(
        data: (banks) => _BankList(banks: banks),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('加载失败：$e')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => ref.read(importControllerProvider.notifier).pickAndImport(),
        icon: const Icon(Icons.file_upload),
        label: const Text('导入题库'),
      ),
    );
  }

  void _listenForImportResult(BuildContext context, WidgetRef ref) {
    ref.listen(importControllerProvider, (previous, next) {
      next.whenOrNull(
        data: (result) {
          if (result != null) {
            final errorMsg = result.errors.isNotEmpty
                ? '\n跳过 ${result.errors.length} 行无法识别的内容'
                : '';
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '导入成功：${result.bankName}，共 ${result.questionCount} 题$errorMsg',
                ),
              ),
            );
            ref.read(homeControllerProvider.notifier).load();
            ref.read(importControllerProvider.notifier).clear();
          }
        },
        error: (e, _) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('导入失败：$e')),
          );
          ref.read(importControllerProvider.notifier).clear();
        },
      );
    });
  }
}

class _BankList extends ConsumerWidget {
  final List<QuestionBank> banks;

  const _BankList({required this.banks});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (banks.isEmpty) {
      return const Center(
        child: Text('暂无题库，点击右下角导入 txt 题库'),
      );
    }

    return ListView.builder(
      itemCount: banks.length,
      itemBuilder: (context, index) {
        final bank = banks[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            title: Text(bank.name),
            subtitle: Text('${bank.questionCount} 题'),
            trailing: _BankMenu(bank: bank),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => BankDetailPage(bank: bank),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BankMenu extends ConsumerWidget {
  final QuestionBank bank;

  const _BankMenu({required this.bank});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      onSelected: (value) async {
        if (value == 'rename') {
          final newName = await _showRenameDialog(context, bank.name);
          if (newName != null && newName.isNotEmpty) {
            await ref.read(homeControllerProvider.notifier).rename(bank.id!, newName);
          }
        } else if (value == 'delete') {
          final confirmed = await _confirmDelete(context);
          if (confirmed == true) {
            await ref.read(homeControllerProvider.notifier).delete(bank.id!);
          }
        }
      },
      itemBuilder: (_) => [
        const PopupMenuItem(value: 'rename', child: Text('重命名')),
        const PopupMenuItem(value: 'delete', child: Text('删除')),
      ],
    );
  }

  Future<String?> _showRenameDialog(BuildContext context, String current) async {
    final controller = TextEditingController(text: current);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('重命名题库'),
        content: TextField(controller: controller),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) async {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: const Text('删除后题库和练习记录将无法恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }
}
