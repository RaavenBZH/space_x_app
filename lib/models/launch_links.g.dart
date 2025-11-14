// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'launch_links.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LaunchLinks _$LaunchLinksFromJson(Map<String, dynamic> json) => LaunchLinks(
  patch: Patch.fromJson(json['patch'] as Map<String, dynamic>),
  webcast: json['webcast'] as String?,
  article: json['article'] as String?,
  wikipedia: json['wikipedia'] as String?,
);

Map<String, dynamic> _$LaunchLinksToJson(LaunchLinks instance) =>
    <String, dynamic>{
      'patch': instance.patch.toJson(),
      'webcast': instance.webcast,
      'article': instance.article,
      'wikipedia': instance.wikipedia,
    };
