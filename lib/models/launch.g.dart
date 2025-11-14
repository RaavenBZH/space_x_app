// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'launch.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Launch _$LaunchFromJson(Map<String, dynamic> json) => Launch(
  id: json['id'] as String,
  name: json['name'] as String,
  details: json['details'] as String?,
  dateUtc: DateTime.parse(json['date_utc'] as String),
  success: json['success'] as bool?,
  rocket: json['rocket'] as String,
  links: LaunchLinks.fromJson(json['links'] as Map<String, dynamic>),
  failures: (json['failures'] as List<dynamic>)
      .map((e) => Failure.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$LaunchToJson(Launch instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'details': instance.details,
  'date_utc': instance.dateUtc.toIso8601String(),
  'success': instance.success,
  'rocket': instance.rocket,
  'links': instance.links.toJson(),
  'failures': instance.failures.map((e) => e.toJson()).toList(),
};
