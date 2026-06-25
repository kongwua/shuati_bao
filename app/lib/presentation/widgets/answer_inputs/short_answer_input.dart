import 'package:flutter/material.dart';

class ShortAnswerInput extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const ShortAnswerInput({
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
        hintText: '填写答案',
        border: OutlineInputBorder(),
      ),
      maxLines: 5,
      minLines: 3,
      onChanged: onChanged,
    );
  }
}
