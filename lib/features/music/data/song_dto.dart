import 'package:json_annotation/json_annotation.dart';

part 'song_dto.g.dart';

@JsonSerializable()
class SongDto {
  const SongDto({
    required this.name,
    required this.artists,
    required this.album,
    this.previewUrl,
  });

  @JsonKey(defaultValue: '')
  final String name;
  @JsonKey(defaultValue: <String>[])
  final List<String> artists;
  @JsonKey(defaultValue: '')
  final String album;
  @JsonKey(name: 'preview_url')
  final String? previewUrl;

  factory SongDto.fromJson(Map<String, dynamic> json) => _$SongDtoFromJson(json);
}
