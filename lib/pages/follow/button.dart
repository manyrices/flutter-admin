import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class FollowButton extends StatefulWidget {
  const FollowButton({super.key});

  @override
  State<FollowButton> createState() {
    return FollowButtonState();
  }
}

class FollowButtonState extends State<FollowButton> {
  bool _status = true;
  bool _loading = false;
  Timer? _timer;
  @override
  Widget build(BuildContext context) {
    final colorTheme = ShadTheme.of(context).colorScheme;
    final icon = _loading
        ? SizedBox.square(
            dimension: 14,
            child: CircularProgressIndicator.adaptive(strokeWidth: 2),
          )
        : Icon(
            _status ? LucideIcons.menu : LucideIcons.plus,
            size: 14,
            color: _status ? colorTheme.primary : colorTheme.primaryForeground,
          );
    return ShadButton.outline(
      size: ShadButtonSize.sm,
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      gap: 4,
      hoverBackgroundColor: _status
          ? colorTheme.primaryForeground
          : Colors.blueAccent,
      backgroundColor: _status
          ? colorTheme.primaryForeground
          : Colors.blueAccent,
      enabled: !_loading,
      leading: icon,
      child: Text(
        _status ? '已关注' : '关注',
        style: TextStyle(
          fontSize: 12,
          color: _status ? colorTheme.primary : colorTheme.primaryForeground,
        ),
      ),
      onPressed: () {
        _timer?.cancel();
        setState(() {
          _loading = true;
        });
        _timer = Timer(const Duration(seconds: 2), () {
          setState(() {
            _loading = false;
            _status = !_status;
          });
        });
      },
    );
  }
}