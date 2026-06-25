import 'package:flutter/material.dart';

class TrueFalseInput extends StatelessWidget {
  final String? value;
  final ValueChanged<String> onChanged;

  const TrueFalseInput({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ChoiceChip(
            label: const Text('正确'),
            selected: value == '正确',
            onSelected: (_) => onChanged('正确'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ChoiceChip(
            label: const Text('错误'),
            selected: value == '错误',
            onSelected: (_) => onChanged('错误'),
          ),
        ),
      ],
    );
  }
}
