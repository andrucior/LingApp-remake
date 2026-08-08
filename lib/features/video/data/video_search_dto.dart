import 'package:json_annotation/json_annotation.dart';

part 'video_search_dto.g.dart';

@JsonSerializable()
class VideoSearchDto {
  const VideoSearchDto({
    required this.videoId,
    required this.title,
    required this.description,
    required this.thumbnail,
  });

  @JsonKey(defaultValue: '')
  final String videoId;
  @JsonKey(defaultValue: '')
  final String title;
  @JsonKey(defaultValue: '')
  final String description;
  @JsonKey(defaultValue: '')
  final String thumbnail;

  factory VideoSearchDto.fromJson(Map<String, dynamic> json) =>
      _$VideoSearchDtoFromJson(json);
}
