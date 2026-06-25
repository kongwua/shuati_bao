import 'package:flutter/material.dart';

class FillBlankInput extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const FillBlankInput({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: TextEditingController(text: value)
        ..selection = TextSelection.collapsed(offset: value.length),
      decoration: const InputDecoration(
        hintText: '填写答案，多个空用 | 分隔',
        border: OutlineInputBorder(),
      ),
      onChanged: onChanged,
    );
  }
}
