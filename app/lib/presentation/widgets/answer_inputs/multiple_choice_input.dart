import 'package:flutter/material.dart';

class MultipleChoiceInput extends StatelessWidget {
  final List<String> options;
  final String value;
  final ValueChanged<String> onChanged;

  const MultipleChoiceInput({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final selected = value.split('').toSet();

    return Column(
      children: options.asMap().entries.map((entry) {
        final index = entry.key;
        final option = entry.value;
        final letter = String.fromCharCode('A'.codeUnitAt(0) + index);
        final isSelected = selected.contains(letter);
        return CheckboxListTile(
          title: Text('$letter. $option'),
          value: isSelected,
          onChanged: (_) {
            final newSet = Set<String>.of(selected);
            if (isSelected) {
              newSet.remove(letter);
            } else {
              newSet.add(letter);
            }
            final sorted = newSet.toList()..sort();
            onChanged(sorted.join());
          },
        );
      }).toList(),
    );
  }
}
