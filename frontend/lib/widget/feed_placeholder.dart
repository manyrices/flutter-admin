import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class FeedPlaceholder extends StatelessWidget {
  const FeedPlaceholder({super.key, required this.text, required this.onRetry});

  final String text;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.muted.withValues(alpha: 0.6),
              border: Border.all(color: scheme.border.withValues(alpha: 0.8)),
            ),
            child: Icon(
              LucideIcons.inbox,
              size: 22,
              color: scheme.mutedForeground,
            ),
          ),
          const SizedBox(height: 10),
          Text(text, style: TextStyle(color: scheme.mutedForeground)),
          const SizedBox(height: 8),
          ShadButton.secondary(onPressed: onRetry, child: const Text('重试')),
        ],
      ),
    );
  }
}
