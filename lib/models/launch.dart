import 'package:json_annotation/json_annotation.dart';
import 'launch_links.dart';
import 'failure.dart';

part 'launch.g.dart';

@JsonSerializable(explicitToJson: true)
class Launch {
  final String id;
  final String name;
  final String? details;
  @JsonKey(name: 'date_utc')
  final DateTime dateUtc;
  final bool? success;
  final String rocket;
  final LaunchLinks links;
  final List<Failure> failures;

  Launch({
    required this.id,
    required this.name,
    this.details,
    required this.dateUtc,
    this.success,
    required this.rocket,
    required this.links,
    required this.failures,
  });

  factory Launch.fromJson(Map<String, dynamic> json) => _$LaunchFromJson(json);
  Map<String, dynamic> toJson() => _$LaunchToJson(this);
}