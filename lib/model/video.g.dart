// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'video.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Video _$VideoFromJson(Map<String, dynamic> json) => Video(
  id: json['id'] as String?,
  cover: json['cover'] as String?,
  duration: (json['duration'] as num?)?.toInt(),
  likeCount: (json['likeCount'] as num?)?.toInt(),
  commentCount: (json['commentCount'] as num?)?.toInt(),
);

Map<String, dynamic> _$VideoToJson(Video instance) => <String, dynamic>{
  'id': instance.id,
  'cover': instance.cover,
  'duration': instance.duration,
  'likeCount': instance.likeCount,
  'commentCount': instance.commentCount,
};
