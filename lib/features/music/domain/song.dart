import 'package:equatable/equatable.dart';

class Song extends Equatable {
  const Song({
    required this.name,
    required this.artists,
    required this.album,
    this.previewUrl,
  });
  final String name;
  final List<String> artists;
  final String album;
  final String? previewUrl;
  factory Song.fromJson(Map<String, Object?> json) => Song(
    name: json['name'] as String? ?? '',
    artists: (json['artists'] as List<Object?>? ?? const [])
        .whereType<String>()
        .toList(),
    album: json['album'] as String? ?? '',
    previewUrl: json['preview_url'] as String?,
  );
  @override
  List<Object?> get props => [name, artists, album, previewUrl];
}
