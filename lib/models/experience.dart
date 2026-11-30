import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  const Experience({
    this.id,
    required this.title,
    required this.description,
    required this.category,
    this.categoryDisplay,
    this.thumbnail,
    this.startedAt,
    this.endedAt,
    this.isCurrent,
    this.duration,
  });

  @JsonKey(includeToJson: false)
  final String? id;
  final String title;
  final String description;
  final String category;
  @JsonKey(includeToJson: false)
  final String? categoryDisplay;
  final String? thumbnail;
  final DateTime? startedAt;
  final DateTime? endedAt;
  @JsonKey(includeToJson: false)
  final bool? isCurrent;
  @JsonKey(includeToJson: false)
  final int? duration;

  bool get ongoing => isCurrent ?? endedAt == null;

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);
  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}
