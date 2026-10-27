import 'package:admin/model/user_info.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// 用户头像，兼容 `url_list` 为空的情况（直接取 `[0]` 会抛 RangeError）。
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.avatar, this.size});

  final Avatar? avatar;
  final Size? size;

  @override
  Widget build(BuildContext context) {
    final urlList = avatar?.urlList;
    return ShadAvatar(
      urlList == null || urlList.isEmpty ? null : urlList.first,
      size: size,
    );
  }
}
