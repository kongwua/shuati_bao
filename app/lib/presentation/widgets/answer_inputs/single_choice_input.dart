import 'package:flutter/material.dart';

class SingleChoiceInput extends StatelessWidget {
  final List<String> options;
  final String? value;
  final ValueChanged<String> onChanged;

  const SingleChoiceInput({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: options.asMap().entries.map((entry) {
        final index = entry.key;
        final option = entry.value;
        final letter = String.fromCharCode('A'.codeUnitAt(0) + index);
        return RadioListTile<String>(
          title: Text('$letter. $option'),
          value: letter,
          groupValue: value,
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        );
      }).toList(),
    );
  }
}
