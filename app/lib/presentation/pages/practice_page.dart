import 'package:flutter/material.dart';

import '../../domain/enums/session_mode.dart';

class PracticePage extends StatelessWidget {
  final int bankId;
  final SessionMode mode;
  final Object? config;

  const PracticePage({
    super.key,
    required this.bankId,
    required this.mode,
    this.config,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(mode.label)),
      body: const Center(child: Text('练习页')),
    );
  }
}
