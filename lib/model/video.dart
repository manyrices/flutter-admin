import 'package:json_annotation/json_annotation.dart';

part 'video.g.dart';

@JsonSerializable()
class Video {
    Video({
        required this.id,
        required this.cover,
        required this.duration,
        required this.likeCount,
        required this.commentCount,
    });

    final String? id;
    final String? cover;
    final int? duration;
    final int? likeCount;
    final int? commentCount;

    factory Video.fromJson(Map<String, dynamic> json) => _$VideoFromJson(json);

    Map<String, dynamic> toJson() => _$VideoToJson(this);

}
