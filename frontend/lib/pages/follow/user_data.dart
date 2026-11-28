import 'package:admin/api/chat.dart';
import 'package:admin/model/global.dart';
import 'package:admin/model/user_info.dart';
import 'package:flutter/material.dart';

class UserData {
  final _query = PageList(pageIndex: 1, pageSize: 10, name: '');
  int _totalPages = 0;
  final list = ValueNotifier<List<UserInfo>>([]);
  void fetchData() async {
    final value = await getUserPageList(_query);
    _totalPages = value.totalPages ?? 0;
    list.value = [...list.value , ...value.list];
  }
  void fetchNexeData() {
    if (_query.pageIndex >= _totalPages) return;
    _query.pageIndex += 1;
    fetchData();
  }
  void fetchByName(String nickname) {
    _query.nickname = nickname;
    _query.pageIndex = 1;
    list.value.clear();
    fetchData();
  }
}
