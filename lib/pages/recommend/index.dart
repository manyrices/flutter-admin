import 'package:admin/config/fetch.dart';
import 'package:flutter/material.dart';
import 'package:admin/widget/adaptive_player.dart';

class RecommendPage extends StatelessWidget {
  const RecommendPage({super.key});
  
  @override
  Widget build(BuildContext context) {
    hello();
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadiusGeometry.all(Radius.circular(8.0))
      ),
      child: ClipRRect(
          borderRadius: BorderRadiusGeometry.all(Radius.circular(8.0)),
          child: AdaptivePlayer(url: 'http://localhost/video/sea.mp4'),
        ),
    );
  }
}
/// 获取视频列表：GET http://localhost/video/all
void hello() {
  Fetch.get<List<dynamic>>('/video/all', silent: true).then((urls) {
    print(urls);
  });
}
