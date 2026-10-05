import 'package:admin/config/config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final TabLinkProvider = NotifierProvider<TabLink, String>(TabLink.new);

class TabLink extends Notifier<String> {
  @override
  String build() {
    return defaultNav;
  }
  
  void changeTabLink(String link) {
    state = link;
  }
}

