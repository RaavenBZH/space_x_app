import 'package:json_annotation/json_annotation.dart';
import 'patch.dart';

part 'launch_links.g.dart';

@JsonSerializable(explicitToJson: true)
class LaunchLinks {
  final Patch patch;
  final String? webcast;
  final String? article;
  final String? wikipedia;

  LaunchLinks({
    required this.patch,
    this.webcast,
    this.article,
    this.wikipedia,
  });

  factory LaunchLinks.fromJson(Map<String, dynamic> json) =>
      _$LaunchLinksFromJson(json);
  Map<String, dynamic> toJson() => _$LaunchLinksToJson(this);
}
