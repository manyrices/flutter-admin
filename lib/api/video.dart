import 'package:admin/config/fetch.dart';

Future<List<String>> loadVideos() async {
  final list = await Fetch.get<List<dynamic>>('/video/all');
  return list?.whereType<String>().toList() ?? const <String>[];
}