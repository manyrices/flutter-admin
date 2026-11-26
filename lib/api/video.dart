import 'package:admin/config/fetch.dart';
import 'package:admin/model/global.dart';
import 'package:admin/model/video.dart';

Future<List<String>> loadVideos() async {
  final list = await Fetch.get<List<dynamic>>('/videos');
  return list?.whereType<String>().toList() ?? const <String>[];
}

Future<ResponsePageList<Video>> loadVideoPageList(PageList data) async {
  final value = await Fetch.get('/videos/page', query: {
    'pageIndex': data.pageIndex,
    'pageSize': data.pageSize
  });
  return ResponsePageList.fromJson(value, Video.fromJson);
}