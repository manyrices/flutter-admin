import 'package:flutter/material.dart';
import 'package:admin/widget/adaptive_player.dart';

class RecommendPage extends StatelessWidget {
  const RecommendPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptivePlayer(
      url: 'http://localhost/video/16.9.mp4',
    );
  }
}
