import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class FeedPlaceholder extends StatelessWidget {
  const FeedPlaceholder({super.key, required this.text, required this.onRetry});

  final String text;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 12),
          ShadButton.secondary(onPressed: onRetry, child: const Text('重试')),
        ],
      ),
    );
  }
}
